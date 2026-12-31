module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [31:0] m[16]; logic [31:0] o; for (genvar i=0;i<4;i++) always_ff @(posedge clk) if (e[i]) m[a][8*i+:8] <= d; always_ff @(posedge clk) o <= m[b]; assign q = o[7:0], r = o[31:24];
endmodule
