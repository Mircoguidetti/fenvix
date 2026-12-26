//C clk=2
interface ifc(input logic [3:0] e = 4'd9); logic [3:0] q; initial q = e; endinterface
module t(input clk, output logic [3:0] y); logic [3:0] z = 2; ifc i(z); always_ff @(posedge clk) begin y <= i.q; end endmodule
