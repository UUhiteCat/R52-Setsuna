"""Check the notice, storage controls and About using in-memory WPF layouts.

python -B tools/installer/check_layout.py
python -B tools/installer/check_layout.py --sizes 1080x708 914x530 800x410 --dpi 125 150 175
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]
PS = r"""
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore,WindowsBase,PresentationFramework
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture
$markup = Get-Content -Raw -Encoding UTF8 -LiteralPath $env:CRYSTAL_TEST_XAML
$failed = 0
$checked = 0
foreach ($size in $env:CRYSTAL_TEST_SIZES.Split(',')) {
    $w, $h = $size.Split('x')
    $viewport = [Windows.Rect]::new(0, 0, [double]$w, [double]$h)
    foreach ($pct in $env:CRYSTAL_TEST_DPI.Split(',')) {
        $scale = [double]$pct / 100.0
        $window = [Windows.Markup.XamlReader]::Parse($markup)
        $root = $window.Content
        $repo = $window.FindName('RepoLink')
        if ($repo -and $repo.Inlines.Count -eq 0) {
            $repo.Inlines.Add("https://github.com/UUhiteCat/R52-Setsuna")
        }
        $notice = $window.FindName('StartupNotice')
        if (!$notice) { throw "StartupNotice unavailable" }
        $notice.Visibility = [Windows.Visibility]::Visible
        $notice.Opacity = 1
        [Windows.Media.VisualTreeHelper]::SetRootDpi($root,[Windows.DpiScale]::new($scale,$scale))
        $root.Measure($viewport.Size)
        $root.Arrange($viewport)
        $root.UpdateLayout()
        $measures = @()
        $passed = $true
        $scroll = $window.FindName('Scroll')
        foreach ($id in @('CopyRepo','NoticeLanguage','Acknowledge','Elevate','Targets','Inspect','Reload',
                          'Install','Remove','Mark','Clear','Backup','ScanCrm','PickCrm','CrmMode','ApplyCrm','RestoreCrm','ElevateCrm',
                          'OpenRepository','LanguageChoice','License','PlayPause','ResetTheme')) {
            if ($id -eq 'Elevate') {
                $notice.Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('Workspace').IsEnabled = $true
                $window.FindName('StateBox').Visibility = [Windows.Visibility]::Collapsed
                foreach ($item in 'Targets','Inspect','Reload','Install','Remove','Purge','Mark','Clear','Backup') {
                    $window.FindName($item).IsEnabled = $false
                }
                $root.UpdateLayout()
            } elseif ($id -eq 'ScanCrm') {
                $window.FindName('Card').Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('Crm').Visibility = [Windows.Visibility]::Visible
                $window.FindName('ElevateCrm').Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('PageTitle').Text = '达芬奇 CRM 修复'
                $window.FindName('CrmPath').Text = 'C:\Program Files\Blackmagic Design\DaVinci Resolve\CrmSdk.dll'
                $window.FindName('CrmMode').SelectedIndex = 1
                $window.FindName('CrmModeHint').Text = '包含 CPU 和 CUDA 修复，另扩大 OpenCL 缓冲区。OpenCL 未经过完整测试，建议使用 CUDA。'
                $scroll.ScrollToHome()
                $root.UpdateLayout()
            } elseif ($id -eq 'ElevateCrm') {
                $window.FindName('ApplyCrm').Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('RestoreCrm').Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('ElevateCrm').Visibility = [Windows.Visibility]::Visible
                $root.UpdateLayout()
            } elseif ($id -eq 'OpenRepository') {
                $window.FindName('Crm').Visibility = [Windows.Visibility]::Collapsed
                $window.FindName('About').Visibility = [Windows.Visibility]::Visible
                $window.FindName('PlayerControls').Visibility = [Windows.Visibility]::Visible
                $window.FindName('PageTitle').Text = '关于软件'
                $window.FindName('PageHint').Text = '切换界面语言，查看运行库许可和开发者信息。'
                $root.UpdateLayout()
                $window.FindName('Scroll').ScrollToHome()
                $root.UpdateLayout()
                $line = $window.FindName('InkLine')
                if ($line.ActualHeight * $scale -lt 1 -or $line.ActualWidth -lt 60) {
                    $failed++
                    $passed = $false
                }
            }
            $b = $window.FindName($id)
            if (!$b -or !$b.Template) { throw "Missing button $id or template" }
            if ($id -in 'Targets','LanguageChoice','CrmMode') {
                $toggle = $b.Template.FindName('Selection',$b)
                $shell = $toggle.Template.FindName('Field',$toggle)
            } else {
                $shell = $b.Template.FindName('Shell',$b)
            }
            if (!$shell -or $shell.ActualHeight -le 0 -or $shell.ActualWidth -le 0) {
                throw "Missing or zero-size Shell on $id"
            }
            if ([Math]::Abs([Windows.Media.VisualTreeHelper]::GetDpi($shell).DpiScaleY - $scale) -gt 0.001) {
                throw "WPF did not apply the requested DPI to $id"
            }
            if ($id -notin 'CopyRepo','NoticeLanguage','Acknowledge') {
                # Keep the tested row in view even on short screens.
                $origin = $b.TranslatePoint([Windows.Point]::new(0,0),$scroll)
                if ($origin.Y -lt 0 -or $origin.Y + $b.ActualHeight -gt $scroll.ViewportHeight) {
                    $scroll.ScrollToVerticalOffset($scroll.VerticalOffset + $origin.Y - 10)
                    $root.UpdateLayout()
                }
            }
            $box = $shell.TransformToAncestor($root).TransformBounds(
                [Windows.Rect]::new(0,0,$shell.ActualWidth,$shell.ActualHeight))
            if ($id -eq 'Elevate') {
                $row = $window.FindName('Elevation').Child
                $label = $row.Children | Where-Object { $_ -is [Windows.Controls.TextBlock] } | Select-Object -First 1
                $icon = $row.Children | Where-Object { $_ -is [Windows.Shapes.Path] } | Select-Object -First 1
                $center = $box.Top + $box.Height / 2
                # A stretched text box can have a centered rectangle but top-aligned ink.
                $offset = 0
                foreach ($part in $label,$icon) {
                    $mid = $part.TranslatePoint([Windows.Point]::new(0,$part.ActualHeight / 2),$root).Y
                    $offset = [Math]::Max($offset,[Math]::Abs($mid - $center) * $scale)
                }
                if ($label.VerticalAlignment -ne 'Center' -or $offset -gt 1.01) {
                    $failed++
                    $passed = $false
                }
                $measures += ('banner={0}, centerError={1:N2}px' -f $label.VerticalAlignment,$offset)
            }
            $node = $shell
            $limit = $viewport.Bottom
            $limiter = 'viewport'
            $other = [Math]::Min($box.Top,[Math]::Min($box.Left,$viewport.Right-$box.Right))
            while ($node -ne $root) {
                $clip = [Windows.Media.VisualTreeHelper]::GetClip($node)
                if ($null -ne $clip) {
                    $bounds = $node.TransformToAncestor($root).TransformBounds($clip.Bounds)
                    if ($bounds.Bottom -lt $limit) {
                        $limit = $bounds.Bottom
                        $limiter = $node.GetType().Name
                        if ($node.Name) { $limiter += '/' + $node.Name }
                    }
                    $other = [Math]::Min($other,[Math]::Min($box.Top-$bounds.Top,
                              [Math]::Min($box.Left-$bounds.Left,$bounds.Right-$box.Right)))
                }
                $node = [Windows.Media.VisualTreeHelper]::GetParent($node)
            }
            $delta = ($limit - $box.Bottom) * $scale
            $other *= $scale
            # An exact fit can lose its bottom stroke when Windows rounds layout
            # and drawing to different pixels. Measure the unused line space too.
            $gap = [double]::PositiveInfinity
            if ($id -eq 'License') {
                $container = $b.Parent
                $inside = $shell.TransformToAncestor($container).TransformBounds(
                    [Windows.Rect]::new(0,0,$shell.ActualWidth,$shell.ActualHeight))
                $gap = $container.ActualHeight - $inside.Bottom
                $measures += ('licensePanelGap={0:N2}dip' -f $gap)
            }
            if ($delta -lt -0.05 -or $other -lt -0.05 -or $gap -lt 2) {
                $passed = $false
                $failed++
            }
            $checked++
            $measures += ('{0} yEnd={1:N2}px bottomGap={2:N2}px ({3})' -f
                           $id,($box.Bottom*$scale),$delta,$limiter)
            if ($other -lt -0.05) { $measures += ('top/side gap={0:N2}px' -f $other) }
        }
        $state = if ($passed) {'PASS'} else {'CLIP-RISK'}
        Write-Output "$state $size $pct%   $($measures -join '   ')"
    }
}
Write-Output "$checked control bounds checked, $failed clipping, alignment or clearance failures."
if ($failed -gt 0) { exit 1 }
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--xaml', type=Path, default=ROOT/'tools/installer/Main.xaml')
    parser.add_argument('--sizes', nargs='+', default=['1100x732','1080x708','914x530','800x410'], help='WPF client sizes in DIP')
    parser.add_argument('--dpi', type=int, nargs='+', default=[100,125,150,175,200,225,250,300],
                        help='Display scale percentages')
    args = parser.parse_args()
    if not all(re.fullmatch(r'[1-9]\d{1,3}x[1-9]\d{1,3}', s) for s in args.sizes):
        parser.error('Expected sizes like 1080x708')
    if not all(50 <= x <= 500 for x in args.dpi):
        parser.error('Expected scale percentages like 125 150 175')
    environment = dict(os.environ, CRYSTAL_TEST_XAML=str(args.xaml.resolve(strict=True)),
                       CRYSTAL_TEST_SIZES=','.join(args.sizes))
    powershell = Path(os.environ['SystemRoot'])/'System32/WindowsPowerShell/v1.0/powershell.exe'

    # WPF can reuse the first process DPI for newly realized template children.
    # Use a fresh dispatcher process for each scale and check the effective DPI.
    def check_scale(dpi):
        return subprocess.run([str(powershell), '-NoProfile', '-NonInteractive', '-STA',
                               '-Command', PS], env=dict(environment, CRYSTAL_TEST_DPI=str(dpi)),
                              stdout=subprocess.PIPE, encoding='utf-8', errors='replace')

    with ThreadPoolExecutor(max_workers=3) as pool:
        results = list(pool.map(check_scale, args.dpi))
    for result in results:
        print(result.stdout, end='')
    return int(any(result.returncode for result in results))


if __name__ == '__main__':
    raise SystemExit(main())
