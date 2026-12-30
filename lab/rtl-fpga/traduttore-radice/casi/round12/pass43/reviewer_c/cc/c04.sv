module c04(input clk, input [7:0] d, output logic [7:0] o); // one struct unpacked mix
 typedef struct { logic [7:0] a; logic [7:0] b; } u_t; u_t u [3]; always_comb u[0].a = d; always_ff @(posedge clk) begin for (int i=1;i<3;i++) u[i].a <= u[i-1].a; end always_comb for (int i=0;i<3;i++) u[i].b = ~u[i].a; assign o = u[2].b ^ u[1].b; endmodule
