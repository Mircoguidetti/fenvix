// interface with modports, array of interfaces, arbiter with mask, packed 2D
interface v03_if #(parameter W=8); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module v03_src #(parameter ID=0)(input logic clk, rst, input logic [3:0] k, v03_if.m p);
  always_ff @(posedge clk) if (rst) begin p.v <= 0; p.d <= 8'(ID); end else if (!p.v || p.r) begin p.v <= k[ID]; p.d <= {p.d[4:0], p.d[7:5]} + 8'(ID) + 8'(k); end
endmodule
module v03(input logic clk, rst, input logic [3:0] k, input logic rdy, output logic v, output logic [7:0] d, output logic [1:0] id, output logic [3:0][2:0] c);
  v03_if #(8) b[4](); logic [3:0] req, gnt, mask; logic [3:0][7:0] dd;
  for (genvar i=0;i<4;i++) begin : g v03_src #(i) s(.clk, .rst, .k, .p(b[i])); assign req[i] = b[i].v; assign dd[i] = b[i].d; assign b[i].r = gnt[i] & (rdy | ~v);
    always_ff @(posedge clk) if (rst) c[i] <= '0; else if (req[i] & ~gnt[i]) c[i] <= c[i] == '1 ? c[i] : c[i] + 1'b1; else c[i] <= c[i] - 3'(|c[i]); end
  wire [3:0] hi = req & mask; assign gnt = |hi ? hi & -hi : req & (~req + 4'd1);
  always_ff @(posedge clk) if (rst) begin v <= 0; mask <= '1; d <= 0; id <= 0; end else if (rdy | ~v) begin v <= |gnt; for (int i=0;i<4;i++) if (gnt[i]) begin d <= dd[i]; id <= 2'(i); mask <= 4'hE << i; end end
endmodule
