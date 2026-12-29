module h3(input logic clk, input logic [2:0] mode, input logic signed [15:0] x, output logic signed [15:0] y, output logic [15:0] g);
 // piecewise-linear sigmoid / gelu con tabella
 localparam logic signed [15:0] SL [0:7] = '{16'sd12,-16'sd40,16'sd99,16'sd300,16'sd600,16'sd420,16'sd77,16'sd5};
 localparam logic signed [15:0] OF [0:7] = '{-16'sd1200,16'sd3,16'sd900,16'sd3000,16'sd9000,16'sd14000,16'sd16000,16'sd16383};
 logic [2:0] s; logic signed [31:0] p; logic signed [16:0] r;
 always_comb begin s = {~x[15],x[14:13]}; p = SL[s]*x; r = 17'((p + 32'sh800) >>> 12) + 17'(OF[s]); unique0 case (mode) 0: y = r > 17'sd32767 ? 16'sh7fff : r < -17'sd32768 ? 16'sh8000 : r[15:0]; 1: y = x[15]?'0:x; 2: y = x >>> 3; 3,4: y = -x; default: y = x; endcase end
 always_ff @(posedge clk) g <= {<<4{y}};
endmodule
