#!/usr/bin/env python3
"""A sunrise-ctl stand-in for Linux: sends its arguments as one control-socket line and prints the reply.
`--timeout N`, `sleep S` and `wait-ready` are handled here. The socket is $SUNRISE_CONTROL."""
import json, os, socket, sys, time

args = sys.argv[1:]
timeout = 30.0
if args[:1] == ['--timeout']:
    timeout, args = float(args[1]), args[2:]


def call(message):
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(timeout)
        sock.connect(os.environ['SUNRISE_CONTROL'])
        sock.sendall((message + '\n').encode())
        return sock.makefile().readline().strip()


if args[:1] == ['sleep']:
    time.sleep(float(args[1]))
elif args[:1] == ['wait-ready']:
    end = time.monotonic() + 300
    while time.monotonic() < end:
        try:
            s = json.loads(call('status'))
            s = s.get('result', s)
            if s.get('player') and s.get('screen') == 'playing':
                break
        except OSError:
            pass
        time.sleep(2)
    print('ready')
else:
    try:
        print(call(' '.join(args)))
    except OSError as e:
        print(json.dumps({'error': str(e)}))
