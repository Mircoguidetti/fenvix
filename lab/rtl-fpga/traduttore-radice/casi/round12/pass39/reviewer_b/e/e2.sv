module t(input logic clk, rst, input logic [3:0] vin, input logic [3:0][1:0] dst, input logic [3:0][15:0] din, input logic [3:0] rdy, output logic [3:0] ack, output logic [3:0] vo, output logic [3:0][15:0] dout);
 logic [3:0][1:0] rr; logic [3:0][3:0] g;
 always_comb begin g='0; for (int o=0;o<4;o++) begin logic f; f=0; for (int k=0;k<4;k++) begin automatic int i = (int'(rr[o])+k)%4; if (!f && vin[i] && dst[i]==o) begin g[o][i]=1; f=1; end end end end
 always_comb begin ack='0; for (int o=0;o<4;o++) for(int i=0;i<4;i++) if (g[o][i] && rdy[o]) ack[i]=1; end
 always_ff @(posedge clk) if (rst) begin rr<='0; vo<='0; end else for(int o=0;o<4;o++) begin if (rdy[o]) begin vo[o]<=|g[o]; for(int i=0;i<4;i++) if(g[o][i]) begin dout[o]<=din[i]; rr[o]<=2'(i+1); end end end
endmodule