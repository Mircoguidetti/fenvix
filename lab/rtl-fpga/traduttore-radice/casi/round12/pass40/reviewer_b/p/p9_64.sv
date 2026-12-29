// score board with 2 levels: per bank per row state machines in one process
module p9_64 #(parameter B=64,R=64)(input clk, rst, input [B-1:0] act, pre, input [B-1:0][5:0] row, output logic [B-1:0] ok); typedef enum logic [1:0] {I,O,P} s_t; s_t s [B][R]; logic [3:0] t [B][R];
 always_ff @(posedge clk) for (int b=0;b<B;b++) for (int r=0;r<R;r++) if (rst) begin s[b][r]<=I; t[b][r]<=0; end else begin if (t[b][r]!=0) t[b][r]<=t[b][r]-1; case (s[b][r]) I: if (act[b]&&row[b]==r) begin s[b][r]<=O; t[b][r]<=5; end O: if (pre[b]&&t[b][r]==0) begin s[b][r]<=P; t[b][r]<=3; end P: if (t[b][r]==0) s[b][r]<=I; default: s[b][r]<=I; endcase end
 always_comb for (int b=0;b<B;b++) ok[b]=s[b][row[b]]==I; endmodule
