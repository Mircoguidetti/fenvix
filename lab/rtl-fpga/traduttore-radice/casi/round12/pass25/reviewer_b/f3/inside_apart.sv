module top(input clk, input [3:0] ptr, input [15:0] d, output logic wrap, output logic [15:0] q);
  wire t = ((ptr + 4'd1) ==? 4'd0) || ((ptr + 4'd1) ==? 20);
  always_ff @(posedge clk) begin wrap <= t; if (t) q <= d; end
endmodule
