module k2(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 always_ff @(posedge clk or negedge rst_n or posedge rst2) if (!rst_n) q <= 1; else if (rst2) q <= 16'hffff; else q <= q + a; always_ff @(posedge clk2) o <= q;
endmodule
