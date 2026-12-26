
package cp; typedef struct packed {int unsigned w; logic [0:3] en; logic [7:0] id;} cfg_t; endpackage
module kr import cp::*; #(parameter cfg_t C = '0)(input a, output [3:0] o, output [7:0] w); assign o = C.en; assign w = C.w + C.id; endmodule
module t_o2 import cp::*; (input clk, input a, output logic [3:0] y1, e1, output [7:0] y2, e2); localparam cfg_t K = '{w: 5, en: '{1, 1, 0, 0}, id: 3}; kr #(.C(K)) k(a, y1, y2); assign e1 = 4'b1100; assign e2 = 8; endmodule
