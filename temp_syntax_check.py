from pathlib import Path
path = Path('lib/screens/admin_dashboard_screen.dart')
text = path.read_text(encoding='utf-8')
stack = []
for idx, ch in enumerate(text, 1):
    if ch == '(':
        stack.append(('(', idx))
    elif ch == ')':
        if stack and stack[-1][0] == '(':
            stack.pop()
        else:
            print('unmatched ) at', idx)
            break
    elif ch == '{':
        stack.append(('{', idx))
    elif ch == '}':
        if stack and stack[-1][0] == '{':
            stack.pop()
        else:
            print('unmatched } at', idx)
            break
    elif ch == '[':
        stack.append(('[', idx))
    elif ch == ']':
        if stack and stack[-1][0] == '[':
            stack.pop()
        else:
            print('unmatched ] at', idx)
            break
else:
    if stack:
        print('unmatched open', stack[-1])
