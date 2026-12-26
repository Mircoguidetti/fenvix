module tmr(input clk, input rst_n, input [63:0] cmp, input ld, input [63:0] v, output logic irq, output logic [63:0] t, input [23:0] div, output logic tk, output logic wd); logic [23:0] c;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin t<=0; c<=0; end else begin if(ld) t<=v; else if(tk) t<=t+1; c <= tk ? 0 : c+1; end
 assign tk = c == div-1; assign irq = t>=cmp; assign wd = &t[40:8] | ~|c[23:3];
endmodule
