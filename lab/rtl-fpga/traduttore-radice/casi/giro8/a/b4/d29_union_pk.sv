module d29_union_pk(input clk, input [7:0] a, output reg [7:0] q); typedef union packed { logic [7:0] w; logic [1:0][3:0] n; } u_t; u_t u; assign u.w = a; always_ff @(posedge clk) q <= {u.n[0], u.n[1]};
endmodule
