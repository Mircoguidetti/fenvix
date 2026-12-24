module p6(input clk, input rst, input [7:0] d, input [2:0] k, output logic [7:0] q, output logic [7:0] r);
  logic [7:0] c;
  always_ff @(posedge clk or posedge rst) if (rst) begin c <= 0; r <= 0; end else begin 
    for (int i = 0; i < 3; i++) for (int j = k; j < 7; j++) begin c[j] <= d[i] ^ c[7-j]; if (r[i]) r[j] <= c[i]; end end
  assign q = c;
endmodule
