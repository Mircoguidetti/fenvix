// parte fissa: registri larghi ai giunti, caricati e letti in fila
(* black_box *) module pezzo(input clk,input [1632:0] i,output [1083:0] o); endmodule
module sopra(input clk,input si,output so);
 (* DONT_TOUCH="yes" *) reg [1632:0] i=0; (* DONT_TOUCH="yes" *) reg [1083:0] c=0; wire [1083:0] o; reg [10:0] t=0;
 always @(posedge clk) begin t<=t+1; i<={i[1631:0],si}; if(t==0) c<=o; else c<={c[1082:0],1'b0}; end
 assign so=c[1083]; pezzo p(.clk(clk),.i(i),.o(o));
endmodule
