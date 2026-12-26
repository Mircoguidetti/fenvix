module t(input clk, input [31:0] a, input [1:0] i, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
typedef struct packed {logic [3:0] h; logic signed [3:0] m; union packed {logic [7:0] b; struct packed {logic [2:0] x; logic [4:0] y;} f;} u; } s_t; s_t [1:0] s; assign s=a;
assign y=s[i[0]].u.f.y; assign e=(i[0]?a[20:16]:a[4:0]); assign y1=s[1].m+s[0].m; assign e1={{28{a[27]&0}},a[27:24]}*0+{{28{a[27]}},a[27:24]}+{{28{a[11]}},a[11:8]};
s_t q; always_comb begin q='{default:'0, h:4'd3, u:'{b:a[7:0]}}; q.u.f.x=a[31:29]; q.u.b[i]=1; y2=q; end always_comb begin e2={4'd3,4'd0,a[7:0]}; e2[7:5]=a[31:29]; e2[i]=1; end
s_t r; assign r='{a[3:0],a[7:4],'{b:a[15:8]}}; assign y3=r; assign e3={a[3:0],a[7:4],a[15:8]};
s_t [1:0] z; always_ff @(posedge clk) begin z[i[1]].u.f.y[i]<=a[0]; z[i[0]].m<=a[7:4]; end assign y4=z;
always_ff @(posedge clk) begin e4[16*i[1]+i]<=a[0]; e4[16*i[0]+8+:4]<=a[7:4]; end
endmodule
