module tb; import tp::*;
  logic clk = 0; st_t want = RUN; logic signed [7:0] a = 3; logic [199:0] big = '1; st_t next, state;
  logic signed [9:2] s; logic [0:199] mixed; logic odd; logic signed [8:0] sum; int n = 0;
  t dut(.*);
  initial forever #5 clk = ~clk;
  initial begin
    repeat (120) begin
      #3 a = 8'(n * 37); big = {big[190:0], 9'(n * 5)}; #1 want = n % 5 == 0 ? STOP : n % 3 == 0 ? IDLE : RUN;
      #2 $display("%0t %s %s %0d %h %b %0d %b", $time, next.name(), state.name(), s, mixed, odd, sum, s < 0); n++;
    end
    $finish;
  end
endmodule
