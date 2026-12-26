// t - clk=2
module t(input clk, rst, input [7:0] d, output reg [127:0] s, output reg [127:0] p, output [63:0] h, output o); reg [127:0] n; always @(posedge clk) if(rst) begin s<=1; p<=0; n<=0; end else begin n<=n+128'd18446744073709551615+d; s<={s[126:0],s[127]^s[125]^s[100]^s[98]}; p<=p+(s>>d[6:0])-n; end assign h=p[95:32]^s[127-:64]; assign o=p>s; endmodule
