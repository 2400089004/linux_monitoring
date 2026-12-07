import logging
import argparse
import json
import re

# ---------------- LOGGING ----------------

logger = logging.getLogger(__name__)
logger.setLevel(logging.DEBUG)

formatter = logging.Formatter(
    '%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)

file_handler = logging.FileHandler('Linux_logs.log', mode='a')
file_handler.setFormatter(formatter)
file_handler.setLevel(logging.DEBUG)

stream_handler = logging.StreamHandler()
stream_handler.setFormatter(formatter)
stream_handler.setLevel(logging.INFO)

logger.addHandler(file_handler)
logger.addHandler(stream_handler)

logger.info("-"*40+" Starting Linux System Monitoring Script "+"-"*40)

# ---------------- ARGUMENT PARSER ----------------

parser = argparse.ArgumentParser(
description='Linux System Monitoring Script'
)

parser.add_argument(
'--cpu-archi',
action='store_true',
help='Collect system information'
)

parser.add_argument(
'--data',
action='store_true',
help='Collect CPU, memory and task details'
)

parser.add_argument(
'--top-output',
type=str,
help='Captured output from top command'
)

parser.add_argument(
'--lscpu-output',
type=str,
help='Captured output from lscpu command'
)

args = parser.parse_args()

# ---------------- SAMPLE INPUT ----------------a

# data = '''
# top - 11:06:10 up 7 days,  6:22,  4 users,  load average: 0.08, 0.05, 0.07
# Tasks: 192 total,   1 running, 191 sleeping,   0 stopped,   0 zombie
# %Cpu(s):  1.2 us,  0.7 sy,  0.0 ni, 97.7 id,  0.3 wa,  0.0 hi,  0.2 si,  0.0 st
# MiB Mem :   7775.4 total,    634.3 free,   4530.5 used,   2913.2 buff/cache
# MiB Swap:    619.5 total,    619.2 free,      0.3 used.   3244.8 avail Mem
# '''


# ---------------- SYSTEM INFORMATION ----------------

def cpu_arch(data):

    list_data = []
    cnt = 0
    for val in data.splitlines():
        list_data.append(val)
    
    prev_key = None

    cpu  = {}
    for val in list_data:
        if val.strip() == '':
            continue
        
        try:
            key, value = val.split(':', 1)
            key = key.strip()
            value = value.strip()
            cpu[key] = value
            prev_key = key
        except  Exception as e:
            if isinstance(cpu.get(prev_key,0),list):
                cpu[prev_key].append(val.strip())
            else:
                l=[cpu[prev_key]] 
                l.append(val.strip())
                cpu[prev_key] = l
            continue
    return cpu


# ---------------- PROCESS METRICS ----------------

def process(cpu, item, key):

    pattern = r'(\d+(?:\.\d+)?)\s+([a-zA-Z%/_-]+)\.?'

    matches = re.findall(pattern, item)

    if not matches:
        logger.warning('Unable to parse item: %s', item)
        return

    for value, metric in matches:

        if metric == 'avail':
            metric = 'available_Mem'
        
        cpu.setdefault(key, {})[metric] = value

        logger.debug(
            'Parsed metric: %s -> %s = %s',
            key, metric, value
        )


# ---------------- CPU DETAILS ----------------

def cpu_details(text):
    
    cpu = {}

    logger.info('Collecting CPU and memory details')

    for line in text.strip().splitlines():

        if ':' not in set(line):
            continue

        key, value = line.split(':', 1)

        key = key.strip()
        value = value.strip()

        if key.startswith('top -'):
            key = "System Information"
            # cpu["System Information"] = value
            # continue

        try:
            process(cpu, value, key)

        except Exception:
            logger.exception('Error processing line: %s', line)

    return cpu


# ---------------- MAIN ----------------

def main():

    result = {}

    if args.cpu_archi:

        if not args.lscpu_output:
            logger.error("Missing lscpu output")
            return

        result.update(cpu_arch(args.lscpu_output))

    if args.data:

        if not args.top_output:
            logger.error("Missing top output")
            return

        result.update(cpu_details(args.top_output))

    try:

        with open('cpu.json', 'a') as file:
            json.dump(result, file, indent=4)

        logger.info('Monitoring data saved successfully')
        
        with open('Output.txt', 'a') as file:
            json.dump(result, file, indent=4)
            file.write("\n\n")
        

    except OSError:
        logger.exception('Unable to save JSON file')


if __name__ == '__main__':
    main()


