virtual class Chan #(parameter int W = 4, parameter type T = logic [W-1:0]); typedef struct packed {logic v; T d;} t; endclass
module top(input clk, input v, input [15:0] a, output logic [15:0] q, output [7:0] size);
  Chan#(16)::t r; always_ff @(posedge clk) r <= '{v: v, d: a};
  assign q = r.v ? r.d : '0; assign size = $bits(r);
endmodule
