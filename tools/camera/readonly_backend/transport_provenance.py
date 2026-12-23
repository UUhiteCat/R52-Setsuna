"""Private provenance registry. Fake transport attributes cannot assert live capture.

This guards accidental/offline fixture provenance. It is not a cryptographic
attestation against a host deliberately editing Python or JSON artifacts.
"""
from pathlib import Path
import sys,weakref,uuid,hashlib,datetime
O=Path(__file__).resolve().parent;WORK=O.parent/'usb'
_SESSIONS=weakref.WeakKeyDictionary()
def _code_file(fn):return Path(fn.__code__.co_filename).resolve()
def _sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def _register_real_wpd_transport(transport,journal_path,native_open_camera,native_factory):
    caller=sys._getframe(1);provider=O/'wpd_readonly.py';factory_path=WORK/'wpd_factory.py';probe_path=WORK/'wpd_probe.py'
    if Path(caller.f_code.co_filename).resolve()!=provider.resolve() or caller.f_code.co_name!='open_transport':raise ValueError('Only the real WPD open_transport body may register provenance')
    if _code_file(native_open_camera)!=factory_path.resolve() or _code_file(native_factory.command)!=factory_path.resolve():raise ValueError('Injected camera/factory transport cannot be live provenance')
    probe=sys.modules.get('wpd_probe');com=getattr(probe,'COM',None)
    if probe is None or Path(getattr(probe,'__file__','')).resolve()!=probe_path.resolve() or com is None or _code_file(com.call)!=probe_path.resolve():raise ValueError('Unknown COM transport source')
    device=caller.f_locals.get('dev')
    if caller.f_locals.get('adapter') is not transport or getattr(transport,'device',None) is not device or type(device) is not com or not getattr(getattr(device,'p',None),'value',0):raise ValueError('Only the opened native COM device may register live provenance')
    _SESSIONS[transport]=dict(transport_source='wpd_native_peek32',provider='wpd_readonly.open_transport',provider_verified=True,provider_file=str(provider),provider_sha256=_sha(provider),
                             native_factory_file=str(factory_path),native_factory_sha256=_sha(factory_path),COM_bridge_file=str(probe_path),COM_bridge_sha256=_sha(probe_path),
                             session_id=str(uuid.uuid4()),journal_file=str(Path(journal_path).resolve()),opened_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                             session_closed=False,service_ended=False,native_reads=[])
def _record_wpd_read(transport,cpu,address,value):
    caller=sys._getframe(1)
    if Path(caller.f_code.co_filename).resolve()!=(O/'wpd_readonly.py').resolve() or caller.f_code.co_name not in ('native_peek32','secondary_peek32'):raise ValueError('Only native WPD read methods may record live replies')
    if transport not in _SESSIONS or type(value) is not int:raise ValueError('Native WPD reply lacks a registered session')
    _SESSIONS[transport]['native_reads'].append(dict(cpu=cpu,address=hex(address),value=hex(value)))
def _finish_real_wpd_transport(transport):
    caller=sys._getframe(1)
    if Path(caller.f_code.co_filename).resolve()!=(O/'wpd_readonly.py').resolve() or caller.f_code.co_name!='open_transport':raise ValueError('Only the real WPD context may finish provenance')
    if transport in _SESSIONS:
        _SESSIONS[transport].update(session_closed=True,service_ended=getattr(transport,'service_ended',False) is True,
                                    closed_utc=datetime.datetime.now(datetime.timezone.utc).isoformat())
def describe_capture_source(transport,read_operations=()):
    try:record=_SESSIONS.get(transport) if transport is not None else None
    except TypeError:record=None
    if record is not None:
        matched=record['native_reads']==list(read_operations)
        return dict(transport_source='wpd_native_peek32',live_camera_capture=bool(read_operations) and matched,simulated=False,offline_simulation=False,
                    transport_provenance={**record,'observed_read_count':len(read_operations),'native_reply_transcript_matches':matched})
    return dict(transport_source='offline_injected_or_unverified_transport' if transport is not None else 'not_opened',live_camera_capture=False,
                simulated=transport is not None,offline_simulation=transport is not None,
                transport_provenance=dict(provider_verified=False,reason='No private native WPD session registration',observed_read_count=len(read_operations)))
