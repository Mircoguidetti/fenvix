module q4(input clk,rst,input [15:0] x,output reg [7:0] c=8'd3,output logic [15:0] y,output logic [3:0] st,output logic m);
 typedef enum {IDLE,LOAD[3],RUN=10,DONE} e; e s,nx; static int cnt=0;
 always_ff @(posedge clk) if(rst) s<=IDLE; else s<=nx; always_comb begin nx=s; unique case(s) IDLE: if(x[0]) nx=LOAD0; LOAD0,LOAD1: nx=s.next(); LOAD2: nx=RUN; RUN: if(x==0) nx=DONE; DONE: nx=IDLE; endcase end
 always @(posedge clk) begin c<=c+1; cnt<=cnt+(s==RUN); end assign st=s; assign y=cnt[15:0]^16'({<<4{x}}); assign m=x ==? 16'b1???_????_????_0001;
endmodule
