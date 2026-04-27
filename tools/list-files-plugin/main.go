// list-files-plugin is a minimal protoc plugin used purely as an observation
// device: for every file the codegen frontend asks us to generate
// (CodeGeneratorRequest.file_to_generate), we emit one tiny <path>.generated.txt
// file. Listing the output directory then tells you exactly which files buf
// considers targets at generation time — which is the property the PR-4501 bug
// silently corrupts when the input is a binary_image.
package main

import (
	"fmt"
	"io"
	"os"

	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/types/pluginpb"
)

func main() {
	in, err := io.ReadAll(os.Stdin)
	if err != nil {
		fmt.Fprintln(os.Stderr, "read stdin:", err)
		os.Exit(1)
	}
	var req pluginpb.CodeGeneratorRequest
	if err := proto.Unmarshal(in, &req); err != nil {
		fmt.Fprintln(os.Stderr, "unmarshal request:", err)
		os.Exit(1)
	}

	resp := &pluginpb.CodeGeneratorResponse{
		SupportedFeatures: proto.Uint64(uint64(pluginpb.CodeGeneratorResponse_FEATURE_PROTO3_OPTIONAL)),
	}
	for _, f := range req.GetFileToGenerate() {
		resp.File = append(resp.File, &pluginpb.CodeGeneratorResponse_File{
			Name:    proto.String(f + ".generated.txt"),
			Content: proto.String("file_to_generate entry: " + f + "\n"),
		})
	}

	out, err := proto.Marshal(resp)
	if err != nil {
		fmt.Fprintln(os.Stderr, "marshal response:", err)
		os.Exit(1)
	}
	if _, err := os.Stdout.Write(out); err != nil {
		fmt.Fprintln(os.Stderr, "write stdout:", err)
		os.Exit(1)
	}
}
