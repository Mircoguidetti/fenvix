interface bi; logic v; logic [3:0] d; function automatic logic isv(); return v; endfunction function automatic logic [3:0] get(); return d+1; endfunction endinterface
module t_h1(input clk, input v, w, output y, e); bi a(), b(); assign a.v=v; assign b.v=w; assign y=a.v & b.isv(); assign e=v&w; endmodule
module t_h2(input clk, input v, w, output y, e); bi a(), b(); assign a.v=v; assign b.v=w; assign y=b.isv(); assign e=w; endmodule
module t_h3(input clk, input [3:0] v, w, output logic [3:0] y, e); bi a(), b(); assign a.d=v; assign b.d=w; always @* y=a.d^b.get(); assign e=v^(w+1); endmodule
module t_h4(input clk, input v, w, output y, e); bi p[2](); assign p[0].v=v; assign p[1].v=w; assign y=p[0].v & p[1].isv(); assign e=v&w; endmodule
module t_h5(input clk, input [3:0] v, w, output logic [3:0] y, e); bi a(), b(); assign a.d=v; assign b.d=w; always @* y=b.get(); assign e=(w+1); endmodule
