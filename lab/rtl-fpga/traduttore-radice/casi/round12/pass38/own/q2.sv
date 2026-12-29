module q2(input logic clk, rst_n, en, input logic [1:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [1:0] y1, output logic [1:0] y2);
logic [1:0] o2 [0:3]; logic [1:0] r [0:1]; assign o2[0]=x, o2[1]=r[0], o2[2]=(o2[1] > z ? o2[1] : z), o2[3]=r[1]; always_ff @(negedge clk) r[0]<=o2[0]+1; always_ff @(negedge clk) r[1]<=o2[2]+1;
logic va; logic [1:0] da; struct packed {logic valid; logic [1:0] data; logic [3:0] id; logic par;} t3; assign t3.par = va & en; assign t3.valid=va, t3.data=da;
always_ff @(negedge clk or negedge rst_n) if (!rst_n) begin va <= 0; da <= '0; end else if (en) begin va <= v[0]; da <= x - da; end
assign t3.id = v ^ va; assign y1 = o2[s%4]; assign y2 = 2'(t3);
endmodule
