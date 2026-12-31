module t(input clk, input [1:0] r, input [2:0] j, input d, output logic [23:0] o);
 typedef struct packed {logic v; logic d;} c_t; c_t [2:0][3:0] v; assign o = v;
 always_ff @(posedge clk) v[r][j[2:0]].v <= d;
endmodule
