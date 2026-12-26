// 8N1 serial echo. DIV is clocks per bit (>=4); FIFO depth is four bytes.
module uart #(parameter DIV=16)(
 input wire clk, reset, rx, pause_tx,
 output wire tx, output reg framing_error, overflow);
 reg meta, sync;
 reg [7:0] data;
 reg [3:0] bit_no, left;
 reg [9:0] shift;
 reg [7:0] fifo[0:3];
 reg [1:0] head, tail;
 reg [2:0] count;
 integer sample_timer, send_timer;
 wire pop = !left && count!=0 && !pause_tx;
 wire stop_sample = bit_no==10 && sample_timer==0;
 wire push = stop_sample && sync && (count<4 || pop);
 assign tx = left ? shift[0] : 1'b1;
 always @(posedge clk) begin
   if(reset) begin
     meta<=1; sync<=1; bit_no<=0; left<=0;
     head<=0; tail<=0; count<=0; overflow<=0; framing_error<=0;
     sample_timer<=0; send_timer<=0; data<=0; shift<=0;
   end else begin
     meta<=rx; sync<=meta;
     if(!bit_no) begin
       if(!sync) begin bit_no<=1; sample_timer<=DIV/2-1; end
     end else if(sample_timer!=0) sample_timer<=sample_timer-1;
     else begin
       sample_timer<=DIV-1;
       if(bit_no==1) bit_no<=sync ? 0 : 2;
       else if(bit_no<10) begin data<={sync,data[7:1]}; bit_no<=bit_no+1; end
       else begin
         bit_no<=0;
         if(!sync) framing_error<=1;
         else if(!push) overflow<=1;
       end
     end
     if(push) begin fifo[tail]<=data; tail<=tail+1; end
     if(pop) begin
       shift<={1'b1,fifo[head],1'b0}; head<=head+1;
       left<=10; send_timer<=DIV-1;
     end else if(left!=0) begin
       if(send_timer!=0) send_timer<=send_timer-1;
       else begin shift<={1'b1,shift[9:1]}; left<=left-1; send_timer<=DIV-1; end
     end
     case ({push,pop})
       2'b10: count<=count+1;
       2'b01: count<=count-1;
       default: count<=count;
     endcase
   end
 end
endmodule
