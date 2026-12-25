module ga8(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y);
 genvar g; generate if ($bits(d) > 4) begin : A for (g = 0; g < 8; g = g + 1) begin : B reg r; case (g % 3) 0: always @(posedge clk) r <= d[g]; 1: always @(posedge clk) if (s[0]) r <= d[g]; else r <= A.B[g-1].r; default: always @(negedge clk) r <= A.B[g-2].r ^ s[1]; endcase assign y[g] = r; end end endgenerate
endmodule
