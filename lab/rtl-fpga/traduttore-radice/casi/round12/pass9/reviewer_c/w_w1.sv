module fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] din, output logic [W-1:0] dout, output full, empty);
 logic [W-1:0] mem [D]; logic [$clog2(D):0] cnt; logic [$clog2(D)-1:0] rp, wp;
 assign full = cnt == D, empty = cnt == 0, dout = mem[rp];
 always_ff @(posedge clk or posedge rst) if (rst) begin cnt <= 0; rp <= 0; wp <= 0; end else begin
  if (push && !full) begin mem[wp] <= din; wp <= wp + 1'b1; end if (pop && !empty) rp <= rp + 1'b1;
  cnt <= cnt + (push && !full) - (pop && !empty); end
 assert property (@(posedge clk) disable iff (rst) !(full && empty));
endmodule
module w1(input clk, rst, input [2:0] push, pop, input [7:0] a, output [7:0] q [3], output [2:0] f, e);
 for (genvar g=0; g<3; g++) begin : u fifo #(.W(8), .D(4)) i(.clk, .rst, .push(push[g]), .pop(pop[g]), .din(a ^ 8'(g)), .dout(q[g]), .full(f[g]), .empty(e[g])); end
endmodule
