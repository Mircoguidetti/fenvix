// matrix arbiter with update + weighted credits
module t(input clk, rst, input [3:0] req, input [3:0][2:0] weight, output logic [3:0] gnt, output logic [1:0] idx, output logic any);
  logic [3:0][3:0] m; logic [3:0][2:0] cred; logic [3:0] elig;
  always_comb for (int i=0;i<4;i++) elig[i] = req[i] && (cred[i] != 0 || weight[i] == 0);
  wire [3:0] r = |elig ? elig : req;
  for (genvar i=0;i<4;i++) begin : gg
    logic [3:0] beat;
    for (genvar j=0;j<4;j++) if (i==j) assign beat[j] = 1'b0; else assign beat[j] = r[j] & m[j][i];
    assign gnt[i] = r[i] & ~(|beat);
  end
  always_comb begin idx='0; unique case (1'b1) gnt[0]: idx=0; gnt[1]: idx=1; gnt[2]: idx=2; gnt[3]: idx=3; default:; endcase end
  assign any = |gnt;
  always_ff @(posedge clk) if (rst) begin for (int i=0;i<4;i++) begin cred[i] <= weight[i]; for (int j=0;j<4;j++) m[i][j] <= i<j; end end
    else for (int i=0;i<4;i++) begin
      if (gnt[i]) begin m[i] <= '0; for (int j=0;j<4;j++) if (j!=i) m[j][i] <= 1'b1; if (cred[i]!=0) cred[i] <= cred[i]-1; end
      if (~|elig) cred[i] <= weight[i];
    end
endmodule
