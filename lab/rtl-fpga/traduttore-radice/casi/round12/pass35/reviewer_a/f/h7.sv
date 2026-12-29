module t(input clk, input a, input b, output reg q); reg p; task pulse(input x); p<=0; if(x) p<=1; endtask always @(posedge clk) pulse(a); always @(negedge p) q<=b; endmodule
