typedef struct packed {logic [3:0] x; logic [3:0] y;} t; module s(input clk, output t o); initial o='{1,2}; always_ff @(posedge clk) o.x<=o.y+o.x; assign o.y=4'h9; endmodule
module j7(input clk, output t q, output logic [3:0] r); s u(clk,q); initial r=q.x; always_ff @(posedge clk) r<=r^q.y; endmodule
