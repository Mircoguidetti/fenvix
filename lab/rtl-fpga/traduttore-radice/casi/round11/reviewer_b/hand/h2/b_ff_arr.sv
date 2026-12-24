//C clk=2
module b_ff_arr(input clk, input rst_n, input [1:0] wa, ra, input [7:0] d, input we, output [7:0] q, output [31:0] all);
 logic [3:0][7:0] r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= '{default: 8'h11}; else if (we) r[wa] <= d; else r[wa][ra +: 4] <= d[3:0]; assign q = r[ra]; assign all = r; endmodule
