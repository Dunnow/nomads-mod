#!/bin/bash

# Generates arkship and planet entity files for different cultures based on templates.
# The generated files are saved in the 'ships' and 'planets'directory.

# Define specific ARKENTITY values for certain cultures to use instead of their colony ship
declare -A ARKENTITY_VALUES=(
    ["mammalian_01"]="ark_ship_entity"
    ["humanoid_01"]="ark_ship_entity"
)

# Define culture and width list
declare -A CULTURE_WIDTHS=(
    ["mammalian_01"]=5
    ["humanoid_01"]=5
    ["aquatic_01"]=9
    ["arthropoid_01"]=12
    ["avian_01"]=10
    ["cybernetics_01"]=8
    ["fungoid_01"]=9
    ["lithoid_01"]=10
    ["molluscoid_01"]=10
    ["necroid_01"]=9
    ["nemesis_01"]=9
    ["plantoid_01"]=8
    ["reptilian_01"]=9
    ["synthetics_01"]=10
    ["toxoid_01"]=13
)

# Define specific EMISSIVE values for certain cultures
declare -A EMISSIVE_VALUES=(
    ["mammalian_01"]=""
    ["humanoid_01"]=""
    ["aquatic_01"]="5.0"
    ["arthropoid_01"]="4.5"
    ["avian_01"]="4.0"
    ["cybernetics_01"]="0.0"
    ["fungoid_01"]="5.0"
    ["lithoid_01"]="2.0"
    ["molluscoid_01"]="5.0"
    ["necroid_01"]="2.0"
    ["nemesis_01"]="5.0"
    ["plantoid_01"]="10.0"
    ["reptilian_01"]="2.0"
    ["synthetics_01"]="3.0"
    ["toxoid_01"]="5.0"
)

# Define specific WIDTH_OFFSETS values for certain cultures
declare -A WIDTH_OFFSETS=(
    ["mammalian_01"]="5,5,5"
    ["humanoid_01"]="5,5,5"
    ["aquatic_01"]="0,5,5"
    ["arthropoid_01"]="3,5,0"
    ["avian_01"]="5,5,0"
    ["cybernetics_01"]="5,5,0"
    ["fungoid_01"]="5,0,0"
    ["lithoid_01"]="0,5,0"
    ["molluscoid_01"]="0,5,0"
    ["necroid_01"]="5,2.5,0"
    ["nemesis_01"]="2,0,0"
    ["plantoid_01"]="5,5,3"
    ["reptilian_01"]="0,5,0"
    ["synthetics_01"]="0,5,0"
    ["toxoid_01"]="-5,5,3"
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

# Define specific ZOFFSET values for certain cultures
declare -A ZOFFSET_VALUES=(
    ["mammalian_01"]="8"
    ["humanoid_01"]="8"
    ["fungoid_01"]="1"
    ["nemesis_01"]="-6.5"
    ["necroid_01"]="-2"
    ["plantoid_01"]="2"
    ["toxoid_01"]="2"
)

# Define specific YOFFSET values for certain cultures
declare -A YOFFSET_VALUES=(
    ["mammalian_01"]="2"
    ["humanoid_01"]="2"
    ["aquatic_01"]="2"
    ["necroid_01"]="3"
    ["plantoid_01"]="2"
)

# Check if the template files exist
ship_template_file=$(find . -name "*_ships_template.txt")
# planet_template_file=$(find . -name "*_planets_template.txt")

if [ -z "$ship_template_file" ]; then
    echo "Ship template file not found!"
    exit 1
fi

# if [ -z "$planet_template_file" ]; then
#     echo "Planet template file not found!"
#     exit 1
# fi


# Create the output directories if they doesn't exist
ship_output_dir="./ships"
mkdir -p "$ship_output_dir"

# planet_output_dir="./planets"
# mkdir -p "$planet_output_dir"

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

    # Determine the ZOFFSET value
    if [[ -n "${ZOFFSET_VALUES[$culture]}" ]]; then
        ZOFFSET=${ZOFFSET_VALUES[$culture]}
    else
        ZOFFSET="0"
    fi

    # Determine the YOFFSET value
    if [[ -n "${YOFFSET_VALUES[$culture]}" ]]; then
        YOFFSET=${YOFFSET_VALUES[$culture]}
    else
        YOFFSET="0"
    fi

    # Determine the WIDTH_OFFSETS values
    if [[ -n "${WIDTH_OFFSETS[$culture]}" ]]; then
        widthoffset=${WIDTH_OFFSETS[$culture]}
    else
        widthoffset="0,0,0"
    fi

    # Determine the EMISSIVE value
    if [[ -n "${EMISSIVE_VALUES[$culture]}" ]]; then
        emissive="emissive_recolor_crunch = \"${EMISSIVE_VALUES[$culture]}\""
    else
        emissive=""
    fi
    
    # Create a new file replacing CULTURE and ARKENTITY
    new_ship_file="$ship_output_dir/${culture}_nmod_entities.asset"
    awk -v culture="$culture" -v width="$width" -v ark_entity="$ark_entity" -v scale="$scale" -v widthoffset="$widthoffset" -v ZOFFSET="$ZOFFSET" -v YOFFSET="$YOFFSET" -v emissive="$emissive" \
    '{ 
        gsub(/CULTURE/, culture); 
        gsub(/ARKENTITY/, ark_entity); 
        gsub(/EMISSIVE/, emissive);
        # gsub(/ZOFFSET/, ZOFFSET);
        # gsub(/YOFFSET/, YOFFSET);

        split(widthoffset, offsets, ",");
        back_offset = offsets[1] + 0;
        mid_offset = offsets[2] + 0;
        front_offset = offsets[3] + 0;

        while (match($0, /PARTS:[0-9.]+/)) { 
            # Extract the size value
            sizevalue = substr($0, RSTART+6);  # Cut off "PARTS:"

            locator_lines = ""
            part_num = 1
            split("front back mid", parts, " ")
            for (i in parts) {
                part_num = part_num + 1
                part = parts[i]

                if (part == "mid") {
                    offset=mid_offset
                    z_position=ZOFFSET * sizevalue
                } else if (part == "front") {
                    offset=front_offset
                    z_position=(ZOFFSET - 10) * sizevalue
                } else if (part == "back") {
                    offset=back_offset
                    z_position=(ZOFFSET + 10) * sizevalue
                }

                x_position = width * sizevalue + offset  
                y_position = YOFFSET * sizevalue     

                # Construct the locator line
                locator_line1 = "   locator = { name = \"part" part_num "\" position = { " x_position " " y_position " " z_position " }}";
                part_num = part_num + 1
                locator_line2 = "   locator = { name = \"part" part_num "\" position = { -" x_position " " y_position " " z_position " }}";
                locator_lines = locator_lines locator_line1 "\n" locator_line2 "\n";
            }

            # Replace the parts:value with the new locator_lines
            $0 = locator_lines;
        }
        
        while (match($0, /SCALE[0-9.]+/)) { 
            split(substr($0, RSTART+5, RLENGTH-5), parts, "+");
            multiplier = parts[1];  # Extract the number after SCALE
            calculated_value = (scale * multiplier);
            $0 = substr($0, 1, RSTART-1) calculated_value substr($0, RSTART+RLENGTH);
        }

        print 
    }' "$ship_template_file" > "$new_ship_file"
    if [ -f "$new_ship_file" ]; then
        echo "Created ship file: $new_ship_file"
    else
        echo "Failed to create ship file: $new_ship_file"
    fi

    # # Create a new file replacing CULTURE and ARKENTITY for planet entities
    # new_planet_file="$planet_output_dir/${culture}_nmod_planet_entities.asset"
    # awk -v culture="$culture" -v width="$width" -v ark_entity="$ark_entity" -v scale="$scale" -v widthoffset="$widthoffset" -v ZOFFSET="$ZOFFSET" -v YOFFSET="$YOFFSET" \
    # '{ 
    #     gsub(/CULTURE/, culture); 
    #     gsub(/ARKENTITY/, ark_entity); 
    #     print 
    # }' "$planet_template_file" > "$new_planet_file"
    # if [ -f "$new_planet_file" ]; then
    #     echo "Created planet file: $new_planet_file"
    # else
    #     echo "Failed to create planet file: $new_planet_file"
    # fi
done

echo "Files created successfully!"
