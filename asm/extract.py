nr = 0
with open("build/temp", "r", encoding="utf-8") as file:
    for line in file:
        regtype = "G"
        idx = nr
        txt = line.strip()
        txt = txt[-16:]
        if nr > 31:
          regtype = "F"
          idx = nr - 32
        print(f".global _{regtype}PR_{idx:02d};    _{regtype}PR_{idx:02d}: .dword 0x{txt};")
        nr += 1
        if (nr % 32) == 0:
            print("")

