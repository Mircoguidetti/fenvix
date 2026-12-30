module h1(input clk, rst, input [7:0] v, b, input [7:0][15:0] d, input [2:0] ra, input rb, output logic [7:0][15:0] q, output logic [15:0] p);
 logic [1:0][7:0][7:0][15:0] x; logic [2:0] ptr;
 always_ff @(posedge clk) if (rst) ptr <= 0; else ptr <= ptr + 1;
 for (genvar j = 0; j < 8; j++) begin : g always_ff @(posedge clk) if (v[j]) begin x[b[j]][ptr][j] <= d[j]; if (d[j][0]) x[~b[j]][3'd7 - ptr][j][7:0] <= x[b[j]][ptr][j][15:8]; end end
 assign q = x[rb][ra]; always_ff @(posedge clk) p <= x[~rb][ptr][ra];
endmodule
