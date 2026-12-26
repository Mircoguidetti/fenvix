interface bus_if; logic [1:0] sel; logic valid; endinterface
module arb(bus_if a, bus_if b, output logic [3:0] y); always_comb begin unique if (a.valid) y=1; else if (!b.valid) y=2; else y=3; end endmodule
module arb2(bus_if a, bus_if b, output logic [3:0] y); always_comb begin unique if (a.sel==2'd0) y=1; else if (b.sel==2'd1) y=2; else y=3; end endmodule
module leaf(input clk, input d, output logic q); always_ff @(posedge clk) q<=d; endmodule
module t_step(input clk, input [3:0] a, input c, output reg [3:0] y); task ev(input [3:0] x, input m, output [3:0] r); integer i; begin for (i=0;i<4;i=i+2) r[i]=x[i]; if (m) for (i=1;i<4;i=i+2) r[i]=x[i]; end endtask always @(posedge clk) ev(a,c,y); endmodule
