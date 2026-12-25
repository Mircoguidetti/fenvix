module g1(input clk, rst_n, input [7:0] a, b, input [1:0] m, output logic [7:0] y, output logic [7:0] n, output logic [15:0] h);
 logic [7:0] buf_[4]; logic [1:0] p;
 task automatic upd(input logic [7:0] v, output logic [7:0] o, inout logic [15:0] acc); o = v ^ 8'h3c; acc = {acc[7:0], v}; endtask
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= 0; n <= 0; p <= 0; for (int i=0;i<4;i++) buf_[i] <= 8'(i); end else begin : bl
  logic [7:0] t; logic [15:0] ac; ac = h; upd(a, t, ac); h <= ac; 
  begin : sr for (int i=0;i<4;i++) begin if (buf_[i] == b) begin n <= 8'(i); disable sr; end end n <= 8'hff; end
  if (m == 2'd2) begin buf_[p] <= t; p <= p + 2'd1; end if (m[0]) disable bl; y <= t + buf_[p]; end
endmodule
