// t - clk=2
module t(input clk, input [15:0] d, input [3:0] n, output [15:0] rol, ror, output [15:0] asr, output reg [15:0] bs); assign rol=(d<<n)|(d>>(16-n)); assign ror={d,d}>>n; assign asr=$signed(d)>>>n; always @* begin bs=d; if(n[0]) bs={bs[14:0],1'b0}; if(n[1]) bs={bs[13:0],2'b0}; if(n[2]) bs={bs[11:0],4'b0}; if(n[3]) bs={bs[7:0],8'b0}; end endmodule
