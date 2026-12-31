//TOP top
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
typedef struct packed {logic [1:0] c; logic signed [2:0] d;} u_t;
module top(input s_t s, input u_t u, input logic signed [1:0] q, input logic signed [2:0] t3, input a, output logic [7:0] g, h);
  logic signed [1:0] k; assign k = s.g.f;
  always_comb begin g = '0; g[2'(s.g.f)] = a; end
  always_comb begin h = '0; for (int j = 0; j <= 7; j++) if (j == {{30{k[1]}}, k}) h[j] = a; end
endmodule
