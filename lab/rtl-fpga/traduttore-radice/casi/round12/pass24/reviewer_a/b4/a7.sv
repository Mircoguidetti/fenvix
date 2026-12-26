module a7(input clk, input [15:0] a, output logic [15:0] o1, o2, output logic [3:0] o3);
typedef union packed {logic [15:0] w; logic [1:0][7:0] b; struct packed {logic [3:0] op; logic signed [11:0] imm;} f;} u_t; u_t u; assign u.w = a;
assign o1 = u.f.imm; assign o2 = {u.b[0], u.b[1]}; always_ff @(posedge clk) begin u_t v; v = u; v.b[1] = v.b[0]; v.f.op++; o3 <= v.f.op; end
endmodule
