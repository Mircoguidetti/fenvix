module p4(input clk, input [7:0] d, input [2:0] k, output logic [31:0] q, output logic [7:0] r);
  logic [7:0] m[4];
  always_ff @(posedge clk) begin int j; j = k; for (int i = 0; i < 4; i++) begin m[i] <= i == 0 ? d : m[i-1]; j++; r <= j; end end
  assign q = {m[3],m[2],m[1],m[0]};
endmodule
