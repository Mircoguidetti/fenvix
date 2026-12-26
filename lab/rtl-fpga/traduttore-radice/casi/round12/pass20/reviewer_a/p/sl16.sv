
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [1:0][3:0] x; logic y;} t_t; t_t m; always_comb begin m = 0; m.x[c] = a; m.x[!c][2:1] = b; end assign o = m; assign e = c ? {a[3:0], 1'b0, b[1:0], 2'b0} : {1'b0, b[1:0], 1'b0, a[3:0], 1'b0};
endmodule
