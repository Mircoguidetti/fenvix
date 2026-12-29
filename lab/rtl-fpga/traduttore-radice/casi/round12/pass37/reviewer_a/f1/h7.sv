module ff #(parameter W=8, parameter logic [W-1:0] R='0)(input logic clk,rst_n,en, input logic [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<=R; else if(en) q<=d; endmodule
module rstsync(input logic clk, arst_n, tm, output logic rst_n); logic [1:0] s; always_ff @(posedge clk or negedge arst_n) if(!arst_n) s<=0; else s<={s[0],1'b1}; assign rst_n = tm?arst_n:s[1]; endmodule
module h7(input logic clk_a,clk_b, arst_n, tm, input logic en, input logic [7:0] d, output logic [7:0] q, output logic v);
 logic ra,rb; rstsync ua(clk_a,arst_n,tm,ra); rstsync ub(clk_b,arst_n,tm,rb);
 logic t,ts1,ts2,ts3,a1,a2,busy; logic [7:0] h; logic div; 
 ff #(8,8'h5a) uh(clk_a,ra,en&!busy,d,h); ff #(1) ut(clk_a,ra,en&!busy,~t,t); assign busy=t^a2;
 ff #(3) us(clk_b,rb,1'b1,{ts2,ts1,t},{ts3,ts2,ts1}); ff #(2) uk(clk_a,ra,1'b1,{a1,ts3},{a2,a1}); 
 assign v=ts3^ts2; ff #(8) uq(clk_b,rb,v,h,q);
endmodule
