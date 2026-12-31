typedef struct packed {logic v; logic [2:0] tag;} e_t;
module t(input clk, input rst, input [1:0] set, input we, input [2:0] d, output e_t [3:0][2:0] m);
 always_ff @(posedge clk) if (rst) m <= '0; else if (we) for (int w=0;w<3;w++) if (!m[set][w].v) begin m[set][w].v <= 1; m[set][w].tag <= d; break; end
endmodule
