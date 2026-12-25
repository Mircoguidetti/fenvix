module cv_div_if(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, r); logic signed [31:0] x, y;
  always_comb begin if (m) begin x = 32'sh8000_0000; y = -1; end else begin x = a; y = 3; end q = x / y; end
  always_ff @(posedge clk) if (m) begin logic signed [31:0] u, v; u = 32'sh8000_0000; v = -1; r <= u / v; end
endmodule
