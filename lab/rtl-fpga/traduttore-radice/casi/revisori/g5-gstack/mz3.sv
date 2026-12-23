module q(input clk, input rst, input we, input re, input [2:0] a, input [2:0] b, input [31:0] d, input [3:0] be, output logic [31:0] y);
logic [31:0] m [0:7];
always_ff @(posedge clk) begin if (we) begin if (be[0]) m[a][7:0] <= d[7:0]; if (be[1]) m[a][15:8] <= d[15:8]; if (be[2]) m[a][23:16] <= d[23:16]; if (be[3]) m[a][31:24] <= d[31:24]; end if (re) y <= m[b]; end
endmodule
