module top(input clk, input [3:0] ptr, input [15:0] d, output logic wrap, output logic [15:0] q);
  always_ff @(posedge clk) begin wrap <= (ptr + 4'd1) inside {4'd0, 20}; if ((ptr + 4'd1) inside {4'd0, 20}) q <= d; end
endmodule
