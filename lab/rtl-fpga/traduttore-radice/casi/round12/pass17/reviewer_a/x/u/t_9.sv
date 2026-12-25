package pk; typedef enum logic [2:0] {A, B, C = 5, D} e; typedef struct packed { e k; logic [4:0] v; } s; function automatic s mk(e k, logic [4:0] v); return '{k: k, v: v}; endfunction parameter int T [3] = '{3, 5, 7}; localparam real R = 2.5; localparam int RI = $rtoi(R * 4.0); endpackage
module sub #(parameter int W = 4, parameter type T = logic [W-1:0], parameter string S = "x")(input clk, input T a, output T o); if (S == "add") begin : g always_ff @(posedge clk) o <= a + T'(1); end else begin : g always_ff @(posedge clk) o <= ~a; end endmodule
module inv(input a, output o); assign o = ~a; endmodule
module t_9(input clk, input [7:0] a, output logic [7:0] o); let mx(x, y) = x > y ? x : y; always_ff @(posedge clk) o <= mx(a, o - 8'd3); endmodule
