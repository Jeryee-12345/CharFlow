#!/usr/bin/env python3
"""Build candidate Nano 20K in an ASCII temporary path (Gowin Tcl UTF-8 workaround)."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import json
from report_timing import read_summary


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--gowin', default=os.environ.get('GW_SH', 'gw_sh'))
    p.add_argument('--output', type=Path)
    p.add_argument('--colorbars', action='store_true',
                   help='build standalone continuous HDMI bars without firmware')
    a = p.parse_args()
    root = Path(__file__).resolve().parents[1]
    if not a.colorbars:
        subprocess.run(['make', '-C', str(root / 'firmware'),
                        'CROSS_COMPILE='+os.environ.get('CROSS_COMPILE', 'riscv-none-elf-')], check=True)
    output = (a.output or Path('build/colorbars' if a.colorbars else 'build/fpga')).resolve()
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='charflow-gowin-', dir='/tmp') as work:
        stage = Path(work)
        for directory in ['rtl', 'assets', 'constraints', 'project']:
            shutil.copytree(root / directory, stage / directory)
        if not a.colorbars:
            (stage / 'firmware/build').mkdir(parents=True)
            for name in ['firmware.hex', 'gowin_boot_storage.v']:
                shutil.copy2(root / 'firmware/build' / name, stage / 'firmware/build' / name)
        with (output / 'build.log').open('w') as log:
            tcl = 'project/build_colorbars.tcl' if a.colorbars else 'project/build_nano.tcl'
            result = subprocess.run([a.gowin, tcl], cwd=stage,
                                    stdout=log, stderr=subprocess.STDOUT)
        # Keep reviewable reports and bitstream, discard temporary source/netlist cache.
        pnr = stage / 'impl/pnr'
        if pnr.exists():
            for artifact in pnr.iterdir():
                if artifact.suffix in ['.html', '.txt', '.fs']:
                    destination = output / artifact.name
                    if destination.exists():
                        destination.chmod(0o644)
                    shutil.copyfile(artifact, destination)
                    destination.chmod(0o644)
        print(f'Gowin exit code: {result.returncode}; artifacts: {output}')
        if result.returncode:
            raise SystemExit(result.returncode)
        timing = read_summary(output / 'charflow_nano_tr_content.html')
        (output / 'timing_summary.json').write_text(json.dumps(timing, indent=2)+'\n')
        print('STA violations: setup/recovery=%d, hold/removal=%d' % (
            timing['setup_violated_endpoints'], timing['hold_violated_endpoints']))
        if not timing['timing_passed']:
            raise SystemExit('Timing has violations; inspect report before using bitstream')


if __name__ == '__main__':
    main()
