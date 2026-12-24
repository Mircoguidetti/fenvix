module f6(input clk, rst, input [3:0] push, input [3:0][7:0] d, input [1:0] rs, output [7:0] q);
  logic [7:0] fifo [4][8]; logic [3:0][2:0] wp, rp;
  for (genvar i=0;i<4;i++) begin
    always_ff @(posedge clk) begin if (rst) wp[i] <= 0; else if (push[i]) begin fifo[i][wp[i]] <= d[i]; wp[i] <= wp[i] + 1; end end
    always_ff @(posedge clk) if (rst) rp[i] <= 0; else if (rs == i && wp[i] != rp[i]) rp[i] <= rp[i] + 1; end
  assign q = fifo[rs][rp[rs]];
endmodule
