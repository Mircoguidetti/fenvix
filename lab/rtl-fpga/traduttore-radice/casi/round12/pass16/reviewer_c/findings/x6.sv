module x6(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 wire [7:0] w; bufif1 b[7:0](w, d, en); bufif0 c[7:0](w, a[7:0], en); assign o = w;
endmodule
