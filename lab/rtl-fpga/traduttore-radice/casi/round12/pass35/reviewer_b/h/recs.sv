module recs #(parameter N = 8, W = 6)(input logic [N*W-1:0] x, output logic [W+2:0] y);
  generate if (N == 1) begin : b assign y = {3'b0, x}; end
  else begin : g logic [W+2:0] l, r; recs #(.N(N/2), .W(W)) u(.x(x[N*W/2-1:0]), .y(l)); recs #(.N(N-N/2), .W(W)) v(.x(x[N*W-1:N*W/2]), .y(r)); assign y = l + r; end endgenerate
endmodule
module rtop(input logic [47:0] x, output logic [8:0] y); recs #(8, 6) u(x, y); endmodule
