using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;

namespace Rxy.Core.CodeGen;

public class CodeGenRoot
{
    PersistedAssemblyBuilder pab;
    int entryToken;

    public CodeGenRoot(string projectName)
    {
        pab = new PersistedAssemblyBuilder(new AssemblyName(projectName), typeof(object).Assembly);
    }

    public void setEntry(int token)
    {
        // .MetadataToken
        entryToken = token;
    }

    public void Write(string path)
    {
        if (File.Exists(path))
        {
            File.Delete(path);
        }

        using FileStream fs = File.Create(path);
        var meta = pab.GenerateMetadata(out var ilStream, out var fieldData);
        var pe = new ManagedPEBuilder(
            PEHeaderBuilder.CreateExecutableHeader(),
            new MetadataRootBuilder(meta),
            ilStream,
            mappedFieldData: fieldData,
            entryPoint: MetadataTokens.MethodDefinitionHandle(entryToken));

        var blob = new BlobBuilder();
        pe.Serialize(blob);
        blob.WriteContentTo(fs);
    }
}