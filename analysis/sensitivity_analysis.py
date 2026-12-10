"""Reproduce Table III's sensitivity values from the original project WAVs.
Usage: python sensitivity_analysis.py /path/to/EL3010_Modular_DSP
Requirements: numpy, scipy. No input WAVs are changed.
"""
import argparse
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt


def read_mono(path):
    fs_hz, raw = wavfile.read(path)
    assert raw.ndim == 1 and raw.dtype == np.int16, (path, raw.shape, raw.dtype)
    return fs_hz, raw.astype(np.float64) / 32768.0


def power(samples):
    return np.mean(samples**2)


def snr_db(speech, noise):
    assert power(speech) > 0 and power(noise) > 0
    return 10 * np.log10(power(speech) / power(noise))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('project_root', type=Path)
    root = parser.parse_args().project_root
    fs_hz, speech = read_mono(root / 'audio/enhanced/recordings/clean_reference.wav')
    assert fs_hz == 48000
    noise = {}
    for kind in ('white', 'pink'):
        noisy_fs, noisy = read_mono(root / f'audio/noisy/recordings/{kind}_snr6dB_noisy.wav')
        assert noisy_fs == fs_hz and noisy.shape == speech.shape
        noise[kind] = noisy - speech
        assert abs(snr_db(speech, noise[kind]) - 6.0) < 0.01
    high_hz = 2763.28125
    print('prototype_order,cutoff_low_hz,cutoff_high_hz,speech_power_retained_pct,white_improvement_db,pink_improvement_db')
    for order, low_hz in ((2, 50), (3, 50), (4, 50), (2, 100), (2, 150)):
        sos = butter(order, [low_hz, high_hz], btype='bandpass', fs=fs_hz, output='sos')
        filtered_speech = sosfilt(sos, speech)
        retained_pct = 100 * power(filtered_speech) / power(speech)
        delta = [snr_db(filtered_speech, sosfilt(sos, noise[k])) - snr_db(speech, noise[k]) for k in ('white', 'pink')]
        assert np.all(np.isfinite([retained_pct, *delta]))
        print(f'{order},{low_hz},{high_hz},{retained_pct:.4f},{delta[0]:.4f},{delta[1]:.4f}')


if __name__ == '__main__':
    main()
