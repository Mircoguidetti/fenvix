interface apb_if(input logic clk, input logic rst_n); logic sel, en, wr; logic [7:0] addr; logic [31:0] wdata, rdata; logic [3:0] cnt;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt <= 0; else if (sel & en) cnt <= cnt + 1;
  function automatic logic acc(input logic w); return sel & en & (wr == w); endfunction
  modport mst(output sel, en, wr, addr, wdata, input rdata, cnt); modport slv(input sel, en, wr, addr, wdata, cnt, clk, rst_n, output rdata, import acc); endinterface
module slave #(parameter int ID = 0)(apb_if.slv p); logic [31:0] r[4]; 
  always_ff @(posedge p.clk or negedge p.rst_n) if (!p.rst_n) foreach (r[i]) r[i] <= 32'(i + ID); else if (p.acc(1'b1) && p.addr[7:4] == ID) r[p.addr[3:2]] <= p.wdata;
  always_comb p.rdata = p.acc(1'b0) ? r[p.addr[3:2]] ^ 32'(p.cnt) : '0; endmodule
module t(input clk, input rst_n, input [2:0] sel, input en, wr, input [7:0] a, input [31:0] d, output [31:0] q, output [11:0] c);
  apb_if b[3](clk, rst_n); wire [31:0] rd[3];
  for (genvar i = 0; i < 3; i++) begin : g slave #(.ID(i)) s(.p(b[i])); assign b[i].sel = sel[i]; assign b[i].en = en; assign b[i].wr = wr; assign b[i].addr = a; assign b[i].wdata = d; assign rd[i] = b[i].rdata; assign c[4*i+:4] = b[i].cnt; end
  assign q = rd[0] | rd[1] | rd[2];
endmodule
