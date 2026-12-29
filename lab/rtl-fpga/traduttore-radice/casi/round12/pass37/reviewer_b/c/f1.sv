// array of structs through ports, unpacked arrays of packed 2D, partial instance connection
typedef struct packed {logic v; logic signed [8:0] d;} e_t;
module lane #(parameter int ID=0,parameter bit SAT=1)(input clk,input e_t i[2],output e_t o[2],input signed [3:0] g);
 for(genvar k=0;k<2;k++) begin:l logic signed [12:0] m; always_comb m=i[k].d*g; always_ff @(posedge clk) begin o[k].v<=i[k].v; if(i[k].v) o[k].d<= SAT&&(m>255)?9'sd255:SAT&&(m<-256)?-9'sd256:9'(m+ID); end end endmodule
module f1(input clk,input e_t [3:0][1:0] x,input signed [3:0][3:0] g,output e_t [3:0][1:0] y,output logic signed [11:0] s);
 for(genvar i=0;i<4;i++) begin:g_ e_t a[2],b[2]; assign a='{x[i][0],x[i][1]}; lane #(.ID(i),.SAT(i!=2)) u(.clk,.i(a),.o(b),.g(g[i])); assign y[i]={b[1],b[0]}; end
 always_comb begin s=0; foreach(y[i,j]) if(y[i][j].v) s+=y[i][j].d; end
endmodule
