module q(input logic clk, input logic [3:0] x, output logic [3:0] o0);
  string s;
  always_comb case (x) 4'd0: s = "zero"; default: s = "altro"; endcase
  always_ff @(posedge clk) o0 <= x;
endmodule
