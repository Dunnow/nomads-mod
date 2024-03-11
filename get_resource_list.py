# Python script to generate modifiers to add resources.
# Copy and paste them into a static modifiers file.
# For compatibility with nomads mod.

import os


stellaris_path=f'C:\Program Files (x86)\Steam\steamapps\common\Stellaris' # Full path to install directory
directories=[stellaris_path] # Put the path to the mod folder of any mods that are to be supported here. Absolute pathing only

resource_list = set()

ignore_list = ['time']

for directory_path in directories:
    resource_path = directory_path + f'/common/strategic_resources/'
    # Get all stellaris resources
    for file in os.listdir(resource_path):
        if os.path.isfile(os.path.join(resource_path, file)):
            f = open(resource_path+file, 'r')
            # We only assume lines at this level are resource definitions
            indent_level = 0
            for line in f:
                # Remove all whitespace
                line = line.strip()
                line = line.replace(' ', '')
                if line != '': # ignore empty lines
                    if line[0] != '#' and line[0] != '@': # ignore comments and variables
                        if indent_level == 0:
                            #print() # watch out for holdings if not wanted
                            resource_list.add(line[:-2])
                        if '={' in line:
                            indent_level +=1
                        if '}' in line:
                            indent_level -=1
        

sorted_list = []
for element in resource_list:
    if element not in ignore_list:
        sorted_list.append(element)

sorted_list.sort()
for element in sorted_list:
    print('nmod_arkship_'+element+'_income = {'+'\n\t'+'country_base_'+element+'_produces_add = 1'+'\n\t'+'hide_from_country_list = yes'+'\n'+'}')
