module m1(input clk, input push, input [7:0] d, output reg [7:0] top);
  reg [7:0] stack [0:15]; reg [3:0] sp = 0;
  always @(posedge clk) begin
    if (push) begin stack[sp] <= d; sp <= sp + 1; end
    top <= stack[sp-1];
  end
endmodule
