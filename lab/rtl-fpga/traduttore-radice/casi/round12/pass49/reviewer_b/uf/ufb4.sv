//C clk=2
module ufb4(input clk, input c, input [15:0] v, input [1:0][15:0] m, input [11:0][7:0] pk, input struct packed {logic [3:0] g; logic [11:0] f;} st, output logic [7:0] y);
 wire [7:0] t = 8'd12; wire [7:0] u = 8'd1; struct packed {logic [3:0] a, b;} s; assign s = 8'hd3; wire [3:0] ar [2]; assign ar[0] = 13, ar[1] = 14;
 always_comb begin y = 0; for (int i = 0; i < 8; i++) y[i] = v[t[4:1] + i]; end
endmodule
