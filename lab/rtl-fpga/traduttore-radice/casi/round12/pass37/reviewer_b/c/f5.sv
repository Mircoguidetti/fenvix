// task-based, nonblocking in tasks, nested functions, automatic vars; signed for loops down; while loops const
module f5(input clk,rst,input [7:0] a,b,input [1:0] op,output logic [15:0] r,output logic [7:0] st[3],output logic z);
 task automatic push(input [7:0] x); for(int i=2;i>0;i--) st[i]<=st[i-1]; st[0]<=x; endtask
 task pop; begin st[0]<=st[1]; st[1]<=st[2]; end endtask
 function automatic logic [15:0] mulb(input [7:0] x,y); int i; mulb=0; i=0; while(i<8) begin if(y[i]) mulb+=16'(x)<<i; i++; end endfunction
 always_ff @(posedge clk) if(rst) begin foreach(st[i]) st[i]<=8'(i); r<=0; end else begin case(op) 0:push(a); 1:pop; 2:begin push(a^b); r<=mulb(a,b); end 3: begin automatic logic [7:0] t=a; repeat(3) t={t[6:0],t[7]}; st[1]<=t; r[7:0]<=t; end endcase end
 assign z=~|r;
endmodule
