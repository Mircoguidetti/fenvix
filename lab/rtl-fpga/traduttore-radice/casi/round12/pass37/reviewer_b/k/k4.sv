// unpacked struct memory-of-packed, enum loop, default clocking none, generate case, defparam, macro
`define SAT(x,w) ((x)>(1<<(w))-1?(1<<(w))-1:(x))
module stg #(parameter K="A",parameter W=8)(input clk,input [W-1:0] x,output logic [W-1:0] y); generate case(K) "A": always_ff @(posedge clk) y<=`SAT(x*3,W-1); "B": always_ff @(posedge clk) y<=x^{W{x[0]}}; default: assign y=~x; endcase endgenerate endmodule
module k4(input clk,input [7:0] x,output [7:0] a,b,c,output [11:0] d); stg s1(clk,x,a); stg #(.K("B")) s2(clk,a,b); stg #("C") s3(clk,b,c); stg #(.W(12)) s4(clk,{c[3:0],x},d); endmodule
