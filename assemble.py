from pathlib import Path
import re

sourcePath = Path(__file__).parent
sourceLines = [line.strip() for line in (sourcePath / "buttons.s").read_text().splitlines() if line.strip()]
labels, instructions = {}, []
for line in sourceLines:
    if line.endswith(":"):
        labels[line[:-1]] = len(instructions)
    else:
        instructions.append(line)
words = []
for index, line in enumerate(instructions):
    tokens = re.split(r"[\s,()]+", line)
    operation = tokens[0]
    registers = [int(token[2:]) for token in tokens if token.startswith("$r")]
    if operation == "j":
        word = (1 << 27) | labels[tokens[1]]
    elif operation in ("addi", "lw", "sw", "bne"):
        opcode = {"addi": 5, "lw": 8, "sw": 7, "bne": 2}[operation]
        if operation == "bne":
            immediate = labels[tokens[3]] - index - 1
        else:
            immediate = int(tokens[3] if operation == "addi" else tokens[2])
        if not -65536 <= immediate <= 65535:
            raise ValueError(line)
        word = (opcode << 27) | (registers[0] << 22) | (registers[1] << 17) | (immediate & 131071)
    else:
        function = {"and": 2, "or": 3, "sll": 4}[operation]
        shift = int(tokens[3]) if operation == "sll" else 0
        operand = 0 if operation == "sll" else registers[2]
        word = (registers[0] << 22) | (registers[1] << 17) | (operand << 12) | (shift << 7) | (function << 2)
    words.append(f"{word:032b}")
(sourcePath / "buttons.mem").write_text("\n".join(words + ["0" * 32] * 2) + "\n")
