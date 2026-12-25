module c8(input clk, input [7:0] a, b, output logic signed [15:0] y, output logic [7:0] z);
  logic signed [7:0] x1, x2; logic signed [15:0] acc = 0;
  always_ff @(posedge clk) begin x1 <= a; x2 <= b; acc <= acc + x1*x2; y <= acc >>> 2; z <= (x1 / (x2 | 8'sd1)); end
endmodule
