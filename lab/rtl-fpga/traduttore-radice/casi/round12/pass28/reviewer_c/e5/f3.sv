



module f3(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 typedef struct packed {logic [3:0] x, y;} s; s m [3]; always_ff @(posedge clk) if (n == 7) m <= '{default: '{x: 5, y: 6}}; else if (n == 6) m <= '{default: '{default: 4'd3}}; else m[1].x <= a; assign o = {m[0], m[1]} ^ m[2]; endmodule












