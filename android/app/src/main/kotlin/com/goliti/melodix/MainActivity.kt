package com.goliti.melodix

import android.app.RecoverableSecurityException
import android.content.ContentUris
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Activité fournie par audio_service : elle partage le moteur Flutter avec
// le service de lecture en arrière-plan.
//
// Canal « files » : suppression définitive de fichiers audio par la
// médiathèque du système, qui affiche sa propre confirmation (Android 11 et
// plus). Aucune permission d'accès à tous les fichiers n'est demandée.
class MainActivity : AudioServiceActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var pendingUris: List<Uri> = emptyList()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "deleteFiles") {
                    deleteFiles(call.argument<List<String>>("paths").orEmpty(), result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun deleteFiles(paths: List<String>, result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error("busy", "Suppression déjà en cours", null)
            return
        }
        val uris = paths.mapNotNull(::mediaUri)
        if (uris.size != paths.size) {
            result.error("not_found", "Fichier absent de la médiathèque", null)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            pendingResult = result
            val request = MediaStore.createDeleteRequest(contentResolver, uris)
            @Suppress("DEPRECATION")
            startIntentSenderForResult(request.intentSender, REQUEST_DELETE, null, 0, 0, 0)
        } else {
            deleteDirectly(uris, result)
        }
    }

    /// Android 10 et avant : suppression directe ; sur Android 10, le
    /// système peut d'abord demander l'autorisation (RecoverableSecurityException).
    private fun deleteDirectly(uris: List<Uri>, result: MethodChannel.Result) {
        try {
            uris.forEach { contentResolver.delete(it, null, null) }
            result.success(true)
        } catch (error: SecurityException) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                error is RecoverableSecurityException
            ) {
                pendingResult = result
                pendingUris = uris
                @Suppress("DEPRECATION")
                startIntentSenderForResult(
                    error.userAction.actionIntent.intentSender,
                    REQUEST_RECOVER, null, 0, 0, 0,
                )
            } else {
                result.error("denied", "Suppression refusée", null)
            }
        }
    }

    @Deprecated("Remplacé par Activity Result API, indisponible ici")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        val result = pendingResult
        when (requestCode) {
            REQUEST_DELETE -> {
                pendingResult = null
                result?.success(resultCode == RESULT_OK)
            }
            REQUEST_RECOVER -> {
                pendingResult = null
                if (result == null) return
                if (resultCode == RESULT_OK) deleteDirectly(pendingUris, result) else result.success(false)
            }
            else -> @Suppress("DEPRECATION") super.onActivityResult(requestCode, resultCode, data)
        }
    }

    /// Adresse du fichier dans la médiathèque, retrouvée par son chemin.
    private fun mediaUri(path: String): Uri? {
        val collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        @Suppress("DEPRECATION")
        val column = MediaStore.MediaColumns.DATA
        contentResolver.query(
            collection,
            arrayOf(MediaStore.MediaColumns._ID),
            "$column = ?",
            arrayOf(path),
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                return ContentUris.withAppendedId(collection, cursor.getLong(0))
            }
        }
        return null
    }

    private companion object {
        const val CHANNEL = "com.goliti.melodix/files"
        const val REQUEST_DELETE = 4101
        const val REQUEST_RECOVER = 4102
    }
}
