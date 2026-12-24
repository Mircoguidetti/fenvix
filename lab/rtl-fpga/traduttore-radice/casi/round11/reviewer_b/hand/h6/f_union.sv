//C clk=2
module f_union(input clk, input [31:0] x, output logic [31:0] y); typedef union packed { logic [31:0] w; logic [3:0][7:0] b; logic [1:0][15:0] h; } u_t; u_t u; always_ff @(posedge clk) begin u.w <= x; u.b[2] <= x[7:0]; y <= {u.h[0], u.b[3], u.b[1]}; end endmodule
