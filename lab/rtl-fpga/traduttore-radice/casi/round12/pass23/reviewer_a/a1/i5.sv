//# i5
module t(input clk, input [7:0] a, output logic [7:0] o);
typedef struct packed {logic [3:0] a; logic [3:0] b;} s_t; s_t s = '{a:4'h3, b:4'hc}; s_t r; initial r = '{b:s.a, default:4'h9};
always_ff @(posedge clk) begin s <= {s.b, a[3:0]}; r.a <= s.b; r.b <= r.a; end assign o = r; endmodule
