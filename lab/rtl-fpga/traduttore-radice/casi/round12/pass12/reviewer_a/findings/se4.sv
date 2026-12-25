module se4(input clk, input [1:0] i, input [11:0] a, input [79:0] b, output [7:0] y, output [7:0] z, output logic [7:0] w);
 typedef struct packed { logic [63:0] h; logic [2:0][3:0] v; logic [3:0] l; } t;
 typedef struct packed { logic [3:0] h; logic [2:0][3:0] v; logic [3:0] l; } u;
 t s; assign s = {b[63:0], a, b[67:64]};
 u r; assign r = {b[3:0], a, b[67:64]};
 assign y = s.v[i+:2];
 assign z = r.v[i+:2];
 always_ff @(posedge clk) begin w <= 0; w <= r.v[i+:2]; end
endmodule
