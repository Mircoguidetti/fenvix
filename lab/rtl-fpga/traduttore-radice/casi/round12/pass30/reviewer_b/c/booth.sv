// t - clk=2
module t #(parameter N=12)(input clk, input st, input signed [N-1:0] a,b, output reg signed [2*N-1:0] p, output reg v);
 reg signed [N:0] A; reg [N:0] Q; reg signed [N-1:0] M; reg [3:0] c; reg run; wire signed [N:0] S = (Q[1:0]==2'b01)?A+M:(Q[1:0]==2'b10)?A-M:A;
 always @(posedge clk) begin v<=0; if(st&!run) begin A<=0; Q<={b,1'b0}; M<=a; c<=N-1; run<=1; end else if(run) begin {A,Q} <= {S[N],S,Q[N:1]}; c<=c-1; if(c==0) begin run<=0; v<=1; p<={S[N],S[N:1],S[0],Q[N:2]}; end end end
endmodule
