module t(input clk, input [3:0] a, input [1:0] p, output logic y); logic [3:0] rq[0:2]; always @* begin rq[0]=0; rq[1]=a; rq[2]=~a; y = rq[2][p]; rq[2][0] = p[0]; end wire z = rq[2][0]; endmodule
