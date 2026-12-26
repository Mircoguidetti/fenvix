
package cp; typedef struct packed {int unsigned w; logic [0:3] en; logic [7:0] id;} cfg_t; endpackage
module kr import cp::*; #(parameter cfg_t C = '0)(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= a & C.en; endmodule
module t_cfg import cp::*; (input clk, input [3:0] a, output logic [3:0] y1, output logic [3:0] e1); kr #(.C('{w: 5, en: '{1, 1, 0, 0}, id: 3})) k(clk, a, y1); always_ff @(posedge clk) e1 <= a & 4'b1100; endmodule
