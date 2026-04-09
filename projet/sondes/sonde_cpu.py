#!/usr/bin/env python3
from psutil import cpu_percent
from datetime import datetime

cpu_usage = cpu_percent(interval=1)
date = datetime.now().strftime("%s")

xml = "<probe>\n<type>cpu</type>\n<date>" + str(date) + "</date>\n<value>" + str(cpu_usage) + "</value>\n</probe>"
print(xml)
