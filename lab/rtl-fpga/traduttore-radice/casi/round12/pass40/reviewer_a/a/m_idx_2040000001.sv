//C clk=2 rn
module case_2040000001(input clk, rn, c, input signed [3:0] x, y0, input [7:0] d, output [15:0] z);
struct packed {logic [2:0] h; logic [15:0] b; logic t;} m0;
always_ff @(posedge clk) if (!rn) m0 <= '0; else if ((c && (x inside {[0:7]}) & (!(x < 0))) || (x == 7)) m0.b[int'(x)] <= d ^ 0;
wire [7:0] o0 = ((c && (x inside {[0:7]}) & (!(x < 0))) || (x == 7)) ? 8'(m0.b[int'(x)]) : 8'd130;
logic [7:0] p0; always_comb begin p0 = 0; for (int k = 0; k < 16; k++) p0 = {p0[6:0], p0[7] ^ (^m0.b[k])}; end
assign z = {o0, p0};
endmodule
