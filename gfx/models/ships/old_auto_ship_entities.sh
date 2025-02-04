#!/bin/bash

# Define culture and width list
declare -A CULTURE_WIDTHS=(
    ["mammalian_01"]=8
    ["humanoid_01"]=8
    ["aquatic_01"]=11
    ["arthropoid_01"]=15
    ["avian_01"]=9
    ["cybernetics_01"]=9
    ["fungoid_01"]=10
    ["lithoid_01"]=13
    ["molluscoid_01"]=10
    ["necroid_01"]=10
    ["nemesis_01"]=9
    ["plantoid_01"]=13
    ["reptilian_01"]=9
    ["synthetics_01"]=10
    ["toxoid_01"]=14
)

# Define specific ARKENTITY values for certain cultures
declare -A ARKENTITY_VALUES=(
    ["mammalian_01"]="ark_ship_entity"
    ["humanoid_01"]="ark_ship_entity"
)

# Define specific SCALE values for certain cultures
declare -A SCALE_VALUES=(
    ["toxoid_01"]="1.1"
    ["plantoid_01"]="0.8"
    ["necroid_01"]="0.8"
    ["lithoid_01"]="0.8"
    ["mammalian_01"]="0.75"
    ["humanoid_01"]="0.75"
)

# Define specific YOFFSET values for certain cultures
declare -A YOFFSET_VALUES=(
    ["plantoid_01"]="-2"
)

# Define specific ZOFFSET values for certain cultures
declare -A ZOFFSET_VALUES=(
    ["plantoid_01"]="-10"
    ["nemesis_01"]="10"
    ["lithoid_01"]="-10"
    ["toxoid_01"]="-6"
    ["arthropoid_01"]="-10"
    ["aquatic_01"]="-18"
)

# Check if the template file exists
template_file=$(find . -name "*_template.txt")
if [ -z "$template_file" ]; then
    echo "Template file not found!"
    exit 1
fi

# Check if secondary template files (Default and Round) exist
parts_default=$(find . -name "*_parts_template_default.txt")
if [ -z "$parts_default" ]; then
    echo "default parts file not found!"
    exit 1
fi 
parts_round=$(find . -name "*_parts_template_round.txt")
if [ -z "$parts_round" ]; then
    echo "round parts file not found!"
    exit 1
fi
parts_rounder=$(find . -name "*_parts_template_rounder.txt")
if [ -z "$parts_round" ]; then
    echo "round parts file not found!"
    exit 1
fi

#reference the specific file if needed
declare -A PARTS_SCHEMES=(
    ["arthropoid_01"]=$parts_rounder
    ["plantoid_01"]=$parts_rounder
    ["toxoid_01"]=$parts_rounder
    ["lithoid_01"]=$parts_rounder
    ["aquatic_01"]=$parts_round
)

#print contents of parts_default and parts_round, not just the file name:
# cat $parts_default
# cat $parts_round





# Loop through each CULTURE and create corresponding file
for culture in "${!CULTURE_WIDTHS[@]}"; do
    width=${CULTURE_WIDTHS[$culture]}
    
    # Determine the ARKENTITY replacement value
    if [[ -n "${ARKENTITY_VALUES[$culture]}" ]]; then
        ark_entity=${ARKENTITY_VALUES[$culture]}
    else
        ark_entity="${culture}_colony_ship_entity"
    fi

    # Determine the SCALE modifier value
    if [[ -n "${SCALE_VALUES[$culture]}" ]]; then
        scale=${SCALE_VALUES[$culture]}
    else
        scale="1.0"
    fi 

    # Determine the YOFFSET value
    if [[ -n "${YOFFSET_VALUES[$culture]}" ]]; then
        yoffset=${YOFFSET_VALUES[$culture]}
    else
        yoffset="0"
    fi

    # Determine the ZOFFSET value
    if [[ -n "${ZOFFSET_VALUES[$culture]}" ]]; then
        zoffset=${ZOFFSET_VALUES[$culture]}
    else
        zoffset="0"
    fi

    # Determine the parts template to use (round or default)
    if [[ -n "${PARTS_SCHEMES[$culture]}" ]]; then
        parts_template_file=${PARTS_SCHEMES[$culture]}
    else
        parts_template_file=$parts_default
    fi 
    
    # Create a new file replacing CULTURE and ARKENTITY
    new_file="${culture}_nmod_entities.asset"
    awk -v culture="$culture" -v width="$width" -v ark_entity="$ark_entity" -v scale="$scale" -v zoffset="$zoffset" -v yoffset="$yoffset" -v parts_template="$parts_template_file" \
    '{ 
        gsub(/CULTURE/, culture); 
        gsub(/ARKENTITY/, ark_entity); 
        gsub(/YOFFSET/, yoffset);
        gsub(/ZOFFSET/, zoffset);

        while (match($0, /PARTS[0-9]+SIZE[0-9.]+/)) { 
            # Extract the part count and size value
            parts_str = substr($0, RSTART+5);  # Cut off "PARTS"
            split(parts_str, parts_array, "SIZE");  # Split on "SIZE"
            partcount = parts_array[1];  # First part is the part count
            sizevalue = parts_array[2];  # Second part is the size value

            # Get the contents of the corresponding parts file. parts_template is just a file name
            
            print "Part count: " partcount > "/dev/stderr";
            parts_contents = "";
            lines_printed = 0;
            while ((cmd = "cat " parts_template) | getline line) {
                if (lines_printed >= partcount) {
                    break;
                }
                parts_contents = parts_contents line "\n";
                lines_printed++;
            }
            close(cmd);

            # Modify parts contents to replace every "WIDTH" with "SIZE<sizevalue>"
            gsub(/WIDTH/, "SIZE" sizevalue, parts_contents);

            # Replace $0 with the contents of the parts file
            $0 = parts_contents;         
        }

        while (match($0, /SIZE[0-9.]+[+-][0-9.]+/)) { 
            expression = substr($0, RSTART+4, RLENGTH-4);  # Extract the expression after SIZE
            split(expression, parts, /[+-]/);
            base_value = parts[1];  # Extract the base number
            offset = parts[2];  # Extract the offset number
            operator = substr(expression, length(parts[1]) + 1, 1);  # Extract the operator (+ or -)
            
            if (operator == "+") {
                calculated_value = (width * base_value) + offset;
            } else if (operator == "-") {
                calculated_value = (width * base_value) - offset;
            }
            
            $0 = substr($0, 1, RSTART-1) calculated_value substr($0, RSTART+RLENGTH);
        }
        
        while (match($0, /SCALE[0-9.]+/)) { 
            split(substr($0, RSTART+5, RLENGTH-5), parts, "+");
            multiplier = parts[1];  # Extract the number after SCALE
            calculated_value = (scale * multiplier);
            $0 = substr($0, 1, RSTART-1) calculated_value substr($0, RSTART+RLENGTH);
        }
        print 
    }' "$template_file" > "$new_file"
done

echo "Files created successfully!"
