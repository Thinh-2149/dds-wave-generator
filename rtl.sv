module dds_wave_generator(
    input logic clk,
    input logic rst,
    input logic enable,
    input logic [7:0] increment,
    input logic load_phase,
    input logic [7:0] phase_in,
    output logic [7:0] phase,
    output logic [7:0] amplitude
);
always_ff @(posedge clk) begin
    if(rst) phase<=0;
    else if(load_phase) phase<=phase_in;
    else if(enable) phase<=phase+increment;
end
always_comb begin
    case(phase[7:4])
        4'd0: amplitude=8'd128;
        4'd1: amplitude=8'd177;
        4'd2: amplitude=8'd218;
        4'd3: amplitude=8'd245;
        4'd4: amplitude=8'd255;
        4'd5: amplitude=8'd245;
        4'd6: amplitude=8'd218;
        4'd7: amplitude=8'd177;
        4'd8: amplitude=8'd128;
        4'd9: amplitude=8'd79;
        4'd10: amplitude=8'd38;
        4'd11: amplitude=8'd11;
        4'd12: amplitude=8'd0;
        4'd13: amplitude=8'd11;
        4'd14: amplitude=8'd38;
        4'd15: amplitude=8'd79;
    endcase
end
endmodule
