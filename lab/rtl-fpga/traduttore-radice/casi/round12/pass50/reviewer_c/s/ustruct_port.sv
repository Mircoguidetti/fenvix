typedef struct { logic [7:0] x; logic [7:0] z; } u_t; module su (input u_t i, output u_t o); assign o.x = i.z, o.z = i.x + 1; endmodule
module ustruct_port (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
u_t p, q; assign p = '{x: d[7:0], z: d[15:8]}; su u (p, q); always_ff @(posedge clk) y <= {q.x, q.z};
endmodule
