module sub(input clk, input [1:0] h, input [99:0] d, input we, output logic [99:0] q); parameter type T = logic [99:0]; parameter D = 4; T m [D]; wire [1:0] nx; assign nx = m[h][33:32];
always @(posedge clk) begin if (we) m[nx] = d; q = m[h]; end endmodule
module t(input clk, input [1:0] h, input [99:0] d, input we, output logic [99:0] q, output logic [99:0] r);
typedef struct packed {logic [65:0] a; logic [1:0] n; logic [31:0] b;} e_t; sub u(.*); sub #(.T(e_t), .D(3)) v(.q(r), .d(~d), .*);
endmodule
