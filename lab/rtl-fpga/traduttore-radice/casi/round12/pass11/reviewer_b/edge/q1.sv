// top=t
module t(input clk, rst_n, input [15:0] d, input [3:0] s, input en, output logic [15:0] a, b, c, output logic [3:0] n, output logic z); // reset in many forms
 logic [15:0] r; logic por; initial por=1'b0; always_ff @(posedge clk) por<=1'b1; wire rn = rst_n & por; always_ff @(posedge clk or negedge rn) if (!rn) a<=16'hBEEF; else if (en) a<=a^d;
 logic [3:0] cnt=4'hA; always_ff @(posedge clk) if (cnt!=0) cnt<=cnt-1; wire warm=cnt!=0; always_ff @(posedge clk) if (warm) b<='1; else b<=b-d; assign n=cnt;
 always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) c[7:0]<=8'h11; else c[7:0]<=d[7:0]; end always_ff @(posedge clk) if (s[0]) c[15:8]<=c[7:0];
 logic [1:0] ff; always_ff @(negedge clk or negedge rst_n) if (!rst_n) ff<=0; else ff<={ff[0],en}; assign z=&ff; endmodule
