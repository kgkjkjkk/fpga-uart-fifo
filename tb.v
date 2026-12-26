 `timescale 1ns/1ps
module tb;
 reg clk=0, reset=1, rx=1, hold=0;
 wire tx, frame, overflow;
 uart #(.DIV(8)) dut(clk,reset,rx,hold,tx,frame,overflow);
 always #5 clk=~clk;
 task send;
   input [7:0] v;
   input stop;
   integer i;
   begin
     @(negedge clk); rx=0;
     for(i=0;i<8;i=i+1) begin repeat(8) @(negedge clk); rx=v[i]; end
     repeat(8) @(negedge clk); rx=stop;
     repeat(8) @(negedge clk); rx=1;
   end
 endtask
 task check_byte;
   input [7:0] want;
   integer i;
   begin
     @(negedge tx); repeat(4) @(negedge clk);
     if(tx!==0) $fatal(1,"start");
     for(i=0;i<8;i=i+1) begin
       repeat(8) @(negedge clk);
       if(tx!==want[i]) $fatal(1,"bit %0d of %h",i,want);
     end
     repeat(8) @(negedge clk); if(tx!==1) $fatal(1,"stop");
   end
 endtask
 integer j,k;
 initial begin #500000; $fatal(1,"timeout"); end
 initial begin
   $dumpfile("uart.vcd"); $dumpvars(0,tb);
   repeat(5) @(negedge clk); reset=0;
   fork
     for(j=0;j<256;j=j+1) send(j,1);
     for(k=0;k<256;k=k+1) check_byte(k);
   join
   if(overflow || frame) $fatal(1,"unexpected error");
   hold=1;
   for(j=0;j<5;j=j+1) send(j,1);
   if(!overflow || dut.count!=4) $fatal(1,"overflow");
   hold=0;
   for(k=0;k<4;k=k+1) check_byte(k);
   send(8'ha5,0);
   if(!frame || dut.count!=0) $fatal(1,"framing");
   $display("PASS: 256 bytes, FIFO order, overflow and invalid stop");
   $finish;
 end
endmodule
