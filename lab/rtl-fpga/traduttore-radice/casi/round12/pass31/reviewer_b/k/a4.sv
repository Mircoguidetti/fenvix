// quadrature + debounce with 3 clocks and a divided clock used as data
module a4(input clk, input a_i,b_i, input rst_n, output logic signed [9:0] pos, output logic [3:0] sl, output logic tick); logic [4:0] d; wire sck=d[4]; logic [2:0] a,b; logic aq,bq; 
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) d<=0; else d<=d+1; 
 always_ff @(posedge d[1] or negedge rst_n) if(!rst_n) begin a<=0;b<=0; end else begin a<={a[1:0],a_i}; b<={b[1:0],b_i}; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin aq<=0;bq<=0;pos<=0; end else begin if(&a) aq<=1; else if(~|a) aq<=0; if(&b) bq<=1; else if(~|b) bq<=0; if((&a)&~aq) pos<= bq? pos-1:pos+1; end
 always_ff @(negedge sck) sl<=sl+sck+d[0]; assign tick=sck^d[2]; endmodule
