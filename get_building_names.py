# Simple python script to get internal names for buildings from game files.
# For compatibility with nomads mod building code.
# Run from the main directory as Stellaris/mod install

import os

buildings_path=f'common/buildings/'

for file in os.listdir(buildings_path):
    if os.path.isfile(os.path.join(buildings_path, file)):
        f = open(buildings_path+file, 'r')
        # We only assume lines at this level are building definitions
        indent_level = 0
        for line in f:
            # Remove all whitespace
            line = line.strip()
            line = line.replace(' ', '')
            if line != '': # ignore empty lines
                if line[0] != '#' and line[0] != '@': # ignore comments and variables
                    if indent_level == 0:
                        print(line[:-2]) # watch out for holdings if not wanted
                    if '={' in line:
                        indent_level +=1
                    if '}' in line:
                        indent_level -=1
    
