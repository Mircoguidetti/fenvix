module c620000163(input clk, rn, e, input [15:0] a, b, output [15:0] oq0);
 logic [15:0] q0, tq0; task automatic kq0(input logic [15:0] x, inout logic [15:0] y); if (x > y) begin y = x; return; end y = y - x; endtask always_ff @(posedge clk) begin kq0((a^b), tq0); kq0(16'd2427, tq0); q0 <= tq0; end
 assign oq0 = q0;
endmodule
