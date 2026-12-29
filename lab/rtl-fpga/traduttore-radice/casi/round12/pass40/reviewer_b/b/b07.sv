// async fifo gray, two clocks, sync reset per domain
module sy2 #(parameter W=1)(input clk, rst_n, input [W-1:0] d, output logic [W-1:0] q); (* ASYNC_REG="TRUE" *) logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if(!rst_n) {q,m}<='0; else {q,m}<={m,d}; endmodule
module b07 #(parameter A=3,W=10)(input wclk, rclk, wrst_n, rrst_n, input wv, input [W-1:0] wd, output wr, output rv, output [W-1:0] rd, input rr);
 logic [W-1:0] mem [1<<A]; logic [A:0] wb,wg,rb,rg,wg_r,rg_w; wire [A:0] wbn=wb+(wv&wr), rbn=rb+(rv&rr);
 function automatic [A:0] g(input [A:0] b); g=b^(b>>1); endfunction
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) {wb,wg}<='0; else begin wb<=wbn; wg<=g(wbn); end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) {rb,rg}<='0; else begin rb<=rbn; rg<=g(rbn); end
 always_ff @(posedge wclk) if (wv&wr) mem[wb[A-1:0]]<=wd;
 sy2 #(A+1) s1(wclk,wrst_n,rg,rg_w), s2(rclk,rrst_n,wg,wg_r);
 assign wr = wg != {~rg_w[A:A-1],rg_w[A-2:0]}; assign rv = rg!=wg_r; assign rd=mem[rb[A-1:0]];
endmodule
