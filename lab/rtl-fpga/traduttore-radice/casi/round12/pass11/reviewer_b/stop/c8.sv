// top=t
module t(input clk, rst_n, input [7:0] d, input [2:0] s, output logic [7:0] y, z, output logic [15:0] acc); // blocking pipeline in one always + tasks
 reg [7:0] a,b; task load(input [7:0] v); begin a=v; b=v^8'h5a; end endtask always @(posedge clk or negedge rst_n) if (!rst_n) begin a=0; b=0; y<=0; acc=0; end else begin if (s[0]) load(d); else begin a=b; b=a+1; end y<=a; acc=acc+{8'b0,b}; if (acc[15]) acc=acc-16'h7000; end
 reg [7:0] tmp; always @(posedge clk) begin tmp=d; tmp=tmp<<s; z<=tmp|{7'b0,^tmp}; end endmodule
