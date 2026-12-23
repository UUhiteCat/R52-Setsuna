"""Offline tests of the real fit, binary formats and no-overwrite boundary."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parent))
import calibrate
import complete
import adaptive
import dark_profile
import low_profile
import optical_profile


class BlackProfileTests(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root=Path(temp.name)
        self.dest=self.root/'result'

    def group(self,sub):
        source=self.root/sub
        source.mkdir()
        for iso in calibrate.ISOS:
            for exposure in ('short','long'):
                for k in (0,1):
                    name=f'{iso}-{exposure}-{k}.CR3'
                    (source/name).write_text(sub+name,encoding='ascii')
        return source

    @staticmethod
    def sample(path):
        iso,exposure,_=path.stem.split('-')
        a=np.linspace(-.75,.75,32)[None,None,:]
        return int(iso),exposure,np.broadcast_to(a,(4,21,32)).copy()

    def test_full_and_adaptive_fitting(self):
        # Replace only the CR3 decoder and optical sample sources. The solver,
        # hold-out check, fixed-point encoding and export run without mocks.
        a,b=self.group('A'),self.group('B')
        def anchor(p):
            return np.array([50,30] if p.parent==a else [80,52])*2048
        with patch.object(calibrate,'header'), patch.object(dark_profile,'frame',self.sample), \
                patch.object(adaptive,'read_samples',anchor):
            for mode,source in (('full',a),('dual',self.root)):
                destination=self.dest/mode
                report=calibrate.compute(source,destination,mode)
                self.assertEqual(report['files'],['DGOBLK.CFG'])
                data=(destination/'CFG/DGO_CFG/DGOBLK.CFG').read_bytes()
                self.assertEqual(len(data),5400)
                self.assertEqual((adaptive.decode3 if mode=='dual' else dark_profile.decode)(data)[-1],63)
                metrics=json.loads((destination/'black-validation.json').read_bytes())['validation']
                self.assertEqual(len(metrics[-1]),6)
                self.assertLess(max(metrics[-1][0]['rms_after']),.06)
                with self.assertRaises(ValueError):
                    calibrate.compute(source,destination,mode)
            with patch.object(adaptive,'read_samples',lambda p:anchor(a/'z')):
                with self.assertRaisesRegex(ValueError,'too close'):
                    calibrate.compute(self.root,self.dest/'bad','dual')
            self.assertFalse((self.dest/'bad').exists())

    def test_bad_inputs_never_publish(self):
        folder=self.group('test')
        with self.assertRaisesRegex(ValueError,'64'):
            calibrate.compute(folder,self.dest)
        with self.assertRaisesRegex(ValueError,'lossless'):
            calibrate.compute(folder,self.dest,'full')
        files=calibrate.frames(folder)
        files[1].write_bytes(files[0].read_bytes())
        with self.assertRaisesRegex(ValueError,'duplicate'):
            calibrate.compute(folder,self.dest,'full')
        files[0].unlink()
        for mode in ['full','optical','pairs']:
            with self.assertRaises(ValueError):calibrate.compute(folder,self.dest,mode)
        self.assertFalse(self.dest.exists())

    def fixture(self,apertures=(11,5.6,4),focal=90):
        small,mid,wide=apertures
        keys=complete.requirements(small,small,mid,wide)
        self.assertEqual(sum(keys.values()),64)
        shots={}
        for key,count in keys.items():
            for i in range(count):
                path=self.root/f'IMG_{(len(shots)*43+11)%64:04d}.Cr3'
                path.write_bytes(path.name.encode())
                shots[path]=[focal,key,i]
        return shots

    def solve_fixture(self,shots,kind='ok'):
        def identify(path,header):
            return tuple(shots[path][:2])

        def read(path,key,base):
            crop,ap,iso,speed=key
            i=shots[path][2]
            ramp=np.broadcast_to(np.linspace(-.8,.8,32),(4,21,32)).copy()
            if not crop:
                delta=0 if kind in ('flat','unchanged') else int(i>=2)
                sums=np.array([200-96*delta,183-26*delta])*2048
                if ap==base:
                    if kind in ('flat','unchanged'):
                        ref=(calibrate.DEFAULTS/'DGOBLK.CFG').read_bytes()
                        field=dark_profile.predict(adaptive.grid(ref,sums))
                        return sums,field+(ramp if kind=='flat' else 0)
                    if kind=='bad_holdout' and speed==4:
                        ramp=-ramp
                    return sums,ramp
                return sums,1965.5,np.full(4,14.),ramp[[0,3]]
            if iso==250:
                green=1818. if ap==base else 1904.
                if kind=='weak_optics':green=1818.
                return green,5.+3*i,np.full(4,0. if ap==base else 8.),np.zeros((2,13,24))
            return (1818. if ap==base else 1965.),5.+3*i,np.full(4,0. if ap==base else 14.),np.zeros((2,13,24))

        with patch.object(complete,'identify',identify), patch.object(complete,'read_sample',read):
            return calibrate.compute(self.root,self.dest)

    def test_one_unordered_folder_fits_three_files(self):
        report=self.solve_fixture(self.fixture())
        self.assertEqual(set(report['files']),{'DGOBLK.CFG','DGOLOW.CFG','DGOAPS.CFG'})
        folder=self.dest/'CFG/DGO_CFG'
        self.assertEqual(sorted(p.name for p in folder.iterdir()),report['files'])
        summary=json.loads((self.dest/'black-validation.json').read_bytes())
        self.assertEqual(summary['spatial'],'measured')
        self.assertEqual(summary['optical'],'measured')
        self.assertEqual(summary['frames'],64)
        self.assertEqual(summary['secondary'],'reference')
        data=(folder/'DGOBLK.CFG').read_bytes()
        self.assertEqual(adaptive.decode3(data)[1].tolist(),[[200,183],[104,157]])
        low=low_profile.decode((folder/'DGOLOW.CFG').read_bytes())
        default=low_profile.decode((calibrate.DEFAULTS/'DGOLOW.CFG').read_bytes())
        self.assertTrue(np.array_equal(low[6],default[6]))
        self.assertTrue(low[0][0]<low[-1]<low[0][1])
        optical_profile.decode((folder/'DGOAPS.CFG').read_bytes())

    def test_inseparable_focus_keeps_reference_difference(self):
        self.solve_fixture(self.fixture((16,11,8),135),'flat')
        info=json.loads((self.dest/'black-validation.json').read_bytes())
        self.assertEqual(info['spatial'],'common_residual')
        self.assertEqual(info['optical'],'reference')
        folder=self.dest/'CFG/DGO_CFG'
        before=adaptive.decode3((calibrate.DEFAULTS/'DGOBLK.CFG').read_bytes())[0]
        after=adaptive.decode3((folder/'DGOBLK.CFG').read_bytes())[0]
        self.assertTrue(np.array_equal(after[0]-before[0],after[1]-before[1]))

    def test_weak_optical_separation_keeps_valid_focus_measurements(self):
        result=self.solve_fixture(self.fixture((16,8,5.6),200),'weak_optics')
        info=json.loads((self.dest/'black-validation.json').read_bytes())
        self.assertEqual(info['spatial'],'measured')
        self.assertEqual(info['optical'],'reference')
        self.assertIn('沿用内置值',result['summary'])
        for n in ('DGOAPS.CFG','DGOLOW.CFG'):
            self.assertEqual((self.dest/'CFG/DGO_CFG'/n).read_bytes(),(calibrate.DEFAULTS/n).read_bytes())

    def test_no_improvement_does_not_invent_data(self):
        self.solve_fixture(self.fixture(),'unchanged')
        info=json.loads((self.dest/'black-validation.json').read_bytes())
        self.assertEqual(info['spatial'],'reference')
        for name in info['files']:
            self.assertEqual((self.dest/'CFG/DGO_CFG'/name).read_bytes(),(calibrate.DEFAULTS/name).read_bytes())

    def test_failed_holdout_does_not_publish_partial_profiles(self):
        with self.assertRaisesRegex(ValueError,'held-out'):
            self.solve_fixture(self.fixture(),'bad_holdout')
        self.assertFalse(self.dest.exists())

    def test_fixed_focal_length_duplicate_and_group_counts(self):
        shots=self.fixture()
        paths=list(shots)
        shots[paths[0]][0]+=5
        with self.assertRaisesRegex(ValueError,'focal length'):
            self.solve_fixture(shots)
        shots[paths[0]][0]-=5
        shots[paths[0]][1]=shots[paths[5]][1]
        with self.assertRaisesRegex(ValueError,'Actual vs required'):
            self.solve_fixture(shots)
        shots[paths[0]][1]=shots[paths[1]][1]
        paths[0].write_bytes(paths[1].read_bytes())
        with self.assertRaisesRegex(ValueError,'duplicate'):
            self.solve_fixture(shots)
        self.assertFalse(self.dest.exists())

    def test_uniform_spatial_map_has_exact_q4_mean_and_no_axis(self):
        q=np.full((2,4,21,32),-13)
        data=adaptive.encode3(q,np.array([[190,200],[130,110]])*2048)
        totals=np.array([150,150])*2048
        means,tiles=complete.spatial_stats(data,totals)
        self.assertTrue(np.all(means==-13/16))
        self.assertTrue(np.all(tiles==-13/16))
        out=complete.residual((totals,1950.,means,tiles),data)
        self.assertTrue(np.all(out[1]==0))
        self.assertTrue(np.all(out[2]==0))

    def test_bundled_tables(self):
        d=calibrate.DEFAULTS
        self.assertEqual(set(p.name for p in d.iterdir()),
                         {'DGO28.TBL','DGOBLK.CFG','DGOLOW.CFG','DGOAPS.CFG','DGORAW.CFG'})
        adaptive.decode3((d/'DGOBLK.CFG').read_bytes())
        low_profile.decode((d/'DGOLOW.CFG').read_bytes())
        optical_profile.decode((d/'DGOAPS.CFG').read_bytes())
        self.assertEqual((d/'DGO28.TBL').stat().st_size,28*4*16384*4)
        import struct,zlib
        raw=(d/'DGORAW.CFG').read_bytes()
        self.assertEqual(struct.unpack('<8sIIII',raw),(b'R52DGO1\0',1,0,0,zlib.crc32(raw[:-4])))


if __name__=='__main__':
    unittest.main()
