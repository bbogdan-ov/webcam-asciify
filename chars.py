# Generates GLSL code which is looking up for an ascii char based on pixel lightness

chars = "$@B%8&WM#*oahkbdpqwmZO0QLCJUYXzcvunxrjft/\\|()1{}[]?-_+~<>i!lI;:,\"^`'."

print("// Generated using ./chars.py")
print("float lookup_char(float lightness) {")

print(f"\tfloat idx = lightness * {len(chars)-1}.0;")

first = True
for i, char in enumerate(chars):
    char_idx = ord(char)

    if first:
        print("\tif", end = "")
    else:
        print(" else if", end = "")

    print(f" (idx >= {len(chars) - i}.0) {{")
    print(f"\t\treturn {char_idx}.0; // {char}")
    print("\t}", end = "")

    first = False

print("")
print("\treturn 0.0;")
print("}")
