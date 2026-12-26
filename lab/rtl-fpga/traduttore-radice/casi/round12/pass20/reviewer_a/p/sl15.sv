
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic [3:0] x, y;} t_t; t_t m [2]; always_ff @(posedge clk) begin m[c].x <= a; m[!c].y <= b; end assign o = {m[0], m[1]}; logic [15:0] z; always_ff @(posedge clk) if (c) begin z[7:4] <= a; z[11:8] <= b; end else begin z[15:12] <= a; z[3:0] <= b; end assign e = z;
endmodule
