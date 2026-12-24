module b_fifo(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); logic [7:0] m [0:7]; logic [3:0] wp, rp; wire full = (wp[2:0]==rp[2:0]) && (wp[3]!=rp[3]); wire empty = wp==rp;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp <= '0; else if (a && !full) wp <= wp + 1'b1;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp <= '0; else if (b && !empty) rp <= rp + 1'b1;
always_ff @(posedge clk) if (a && !full) m[wp[2:0]] <= d;
assign q = {full, empty, m[rp[2:0]]}; always_ff @(posedge clk) if (b) p <= m[rp[2:0]]; endmodule
