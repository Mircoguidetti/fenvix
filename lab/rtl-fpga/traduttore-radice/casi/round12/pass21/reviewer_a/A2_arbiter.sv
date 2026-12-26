interface req_if; logic valid; logic [7:0] data; endinterface
module arb(req_if m[2], output logic [7:0] y);
  always_comb begin
    y = 8'h00;
    unique if (m[0].valid)       y = m[0].data;   // first
    else if (!m[1].valid)        y = 8'hff;       // idle
  end
endmodule
module t(input clk, input v0, v1, input [7:0] d0, d1, output [7:0] y, w);
  req_if i[2](); assign i[0].valid = v0; assign i[1].valid = v1; assign i[0].data = d0; assign i[1].data = d1;
  arb u(i, y);
  assign w = v0 ? d0 : !v1 ? 8'hff : 8'h00;   // the same, written so that nothing is left to decide
endmodule
