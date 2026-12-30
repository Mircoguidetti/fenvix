module x11(input clk, rst_n, input [1:0] sel, input [7:0] d, output reg [7:0] q); // glitchy clock mux of divided clocks
 reg [2:0] dv; always @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1; reg ck; always @* case (sel) 0: ck = clk; 1: ck = dv[0]; 2: ck = dv[1]; 3: ck = dv[2]; endcase always @(posedge ck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; endmodule
