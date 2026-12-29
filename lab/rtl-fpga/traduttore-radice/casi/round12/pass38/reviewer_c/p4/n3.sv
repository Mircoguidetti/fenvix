module n3(input logic clk, input logic [2:0] i, input logic [2:0] n, input logic [31:0] d, input logic [5:0] w, input logic we, output logic [31:0] q, output logic [31:0] z);
  logic [31:0] q1 [8]; always_ff @(posedge clk) if (we) begin q1[i + 1] <= d; q1[3'(i+n)] <= d + 1; end
  assign q = q1[n + 1]; logic [31:0] r; always_ff @(posedge clk) if (w < 29) r[w +: 4] <= d[3:0]; assign z = r;
endmodule
