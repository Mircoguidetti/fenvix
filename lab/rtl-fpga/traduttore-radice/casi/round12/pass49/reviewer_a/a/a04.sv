//TOP t
// big memory with byte lane chosen by moving position; two ports
module t(input clk, input [7:0] ra, wa, wb, input [3:0] la, lb, input wea, web, input [7:0] da, db, output logic [127:0] q);
  logic [127:0] m [256];
  always_ff @(posedge clk) begin
    if (wea) m[wa][{la,3'd0} +: 8] <= da;
    if (web) m[wb][{lb,3'd0} +: 8] <= db;
    q <= m[ra];
  end
endmodule
