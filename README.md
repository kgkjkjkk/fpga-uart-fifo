# FPGA UART · 四字节 FIFO

A synthesizable 8N1 echo path with independent serial stimulus and sampling.

[串口与队列](uart.v) · [自检测试台](tb.v) · [自动回归](../../actions)

输入经过两级同步，在起始位中点复核电平，之后每隔 DIV 个时钟采样。有效字节进入四槽队列。暂停发送时可故意制造积压。队列满且无法同时出队时丢弃新字节，错误标志保持到复位。

```sh
iverilog -g2012 -s tb -o sim uart.v tb.v
vvp sim
gtkwave uart.vcd
```

测试逐字节发送 0 至 255，在串行输出端逐位检查。随后暂停发送，连续输入 5 个字节，检查前 4 个仍按序输出。最后注入错误停止位。

这是独立的数字仿真示例。默认 DIV=16，仿真取 8，板级使用前需按实际时钟和波特率选取分频数并验证频差。未做引脚约束或板级误码测试。
