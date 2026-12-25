module t(input clk, input [7:0] d, input [2:0] a, output logic [63:0] o); typedef struct packed {logic [3:0] h,l;} e; e [7:0] m; always_ff @(posedge clk) m[a+1].h <= d[3:0]; assign o=m; endmodule
