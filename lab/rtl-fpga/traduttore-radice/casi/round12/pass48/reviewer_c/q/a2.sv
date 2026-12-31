module t (input logic clk, rst_n, input logic [3:0] oe, input logic [3:0][15:0] d, output logic [15:0] q, x, input logic [31:0] w, output logic [31:0] le, br, output logic [4:0] n, c, input logic [2:0] sel, output logic [7:0] pr, cx);
  wire [15:0] bus; for (genvar i = 0; i < 4; i++) begin : g assign bus = oe[i] ? d[i] : 'z; end always_ff @(posedge clk) q <= $onehot(oe) ? bus : '0; always_ff @(negedge clk or negedge rst_n) if (!rst_n) x <= '0; else x <= q + 1;
  assign le = {<<8{w}}, br = {<<{w}}; always_comb begin int i; i = 0; while (i < 32 && !w[i]) i++; n = 5'(i); i = 0; c = 0; do begin c += 5'(w[i]); i++; end while (i < 16); end
  always_comb priority if (sel[0]) pr = d[0][7:0]; else if (sel[1]) pr = d[1][7:0]; else if (sel[2]) pr = d[2][7:0]; else pr = '0; always_comb casex ({sel, oe}) 7'b1xx_xxx1: cx = 1; 7'bx1x_xx1x: cx = 2; 7'b001_0000: cx = 3; default: cx = 0; endcase
  property p; @(posedge clk) disable iff (!rst_n) oe[0] |-> ##1 1'b1; endproperty a1: assert property (p); always @(posedge clk) if (rst_n) assert (n < 32) else $error("n"); initial $display("start"); final $display("end");
endmodule
